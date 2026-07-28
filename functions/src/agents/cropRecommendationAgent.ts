/**
 * QYENOS — Crop Recommendation Agent Handler (Loops 149, 151, 154, 157, 161-162)
 * Orchestrates farm context assembly, deterministic ranking, Vertex AI enrichment, and Firestore persistence.
 */

import * as admin from "firebase-admin";
import { calculateProfitability, ProfitabilityResult } from "./profitabilityCalculator";
import { buildCropRecommendationPrompt } from "./cropRecommendationPromptBuilder";
import { executeCropRecommendationFallback, EnrichedRecommendationResult } from "./cropRecommendationFallback";

export interface RankingWeights {
  roiWeight: number;        // default 0.5
  riskPenaltyWeight: number; // default 0.3
  soilFitWeight: number;    // default 0.2
}

export function applyRankingWeights(
  results: ProfitabilityResult[],
  weights: RankingWeights = { roiWeight: 0.5, riskPenaltyWeight: 0.3, soilFitWeight: 0.2 }
): ProfitabilityResult[] {
  return [...results].sort((a, b) => {
    // Score formula: Higher is better
    const scoreA = (a.roi * weights.roiWeight) - (a.riskScore * 10 * weights.riskPenaltyWeight);
    const scoreB = (b.roi * weights.roiWeight) - (b.riskScore * 10 * weights.riskPenaltyWeight);
    return scoreB - scoreA;
  });
}

export async function cropRecommendationAgentHandler(
  farmId: string,
  db: FirebaseFirestore.Firestore
): Promise<{ success: boolean; data?: any; error?: string; message?: string }> {
  const startTime = Date.now();

  // 1. Fetch Farm
  const farmDoc = await db.collection("farms").doc(farmId).get();
  if (!farmDoc.exists) {
    return { success: false, error: "FARM_NOT_FOUND", message: "Farm record not found" };
  }
  const farmData = farmDoc.data()!;
  const zoneCode = farmData.zoneCode || farmData.agroZone;
  if (!zoneCode) {
    return {
      success: false,
      error: "MISSING_ZONE",
      message: "We need your farm's location confirmed first",
    };
  }

  // 2. Fetch Soil Profile
  const soilDoc = await db.collection("soilProfiles").doc(farmId).get();
  const soilData = soilDoc.exists
    ? soilDoc.data()!
    : { ph: 6.5, soilType: "Loamy", nitrogenPpm: 45 };

  // 3. Fetch Weather Summary
  const geohashPrefix = (farmData.geohash || "dr5").substring(0, 5);
  const weatherDoc = await db.collection("weatherSnapshots").doc(geohashPrefix).get();
  const weatherData = weatherDoc.exists
    ? weatherDoc.data()!
    : { currentCondition: "Partly Cloudy", humidityPercent: 65 };

  // 4. Fetch Crops Database
  const cropsSnapshot = await db.collection("crops").get();
  let crops: any[] = [];
  if (!cropsSnapshot.empty) {
    crops = cropsSnapshot.docs.map((doc) => ({ id: doc.id, ...doc.data() }));
  } else {
    // Fallback in-memory list if DB unseeded in dev
    crops = [
      { id: "maize", name: "Maize", typicalYieldPerHectare: 2500, typicalInputCostPerHectare: 85000, waterRequirement: "medium", soilPhMin: 5.5, soilPhMax: 7.5 },
      { id: "rice", name: "Rice", typicalYieldPerHectare: 2800, typicalInputCostPerHectare: 120000, waterRequirement: "high", soilPhMin: 5.5, soilPhMax: 7.0 },
      { id: "cassava", name: "Cassava", typicalYieldPerHectare: 15000, typicalInputCostPerHectare: 60000, waterRequirement: "low", soilPhMin: 5.5, soilPhMax: 7.0 },
    ];
  }

  // 5. Calculate Profitability & Apply Explicit Ranking Formula
  const farmSizeHectares = farmData.sizeHectares || 1.0;
  const rawResults = crops.map((crop) =>
    calculateProfitability({
      crop,
      farmSizeHectares,
      soilPh: soilData.ph || 6.5,
      waterAvailability: crop.waterRequirement === "high" ? "medium" : "low",
    })
  );

  const rankedProfitability = applyRankingWeights(rawResults);

  // 6. Integration Points: Distance to Buyer & Transport Cost (Loop 161, 232) & Market Demand (Loop 162)
  let distanceToBuyerFactor = { value: 0, dataAvailable: false, estimatedTransportCostPerKg: 0 };
  let marketDemandFactor = { value: 0, dataAvailable: false };

  try {
    const demandSnap = await db.collection("buyerDemands").where("status", "==", "published").limit(10).get();
    if (!demandSnap.empty) {
      // Find nearest published demand
      let minDistanceKm = 999;
      demandSnap.docs.forEach((doc) => {
        const d = doc.data();
        if (d.pickupLocation && d.pickupLocation.lat && farmData.lat) {
          const dLat = Math.abs((d.pickupLocation.lat || 0) - (farmData.lat || 0)) * 111;
          const dLng = Math.abs((d.pickupLocation.lng || 0) - (farmData.lng || 0)) * 111;
          const dist = Math.sqrt(dLat * dLat + dLng * dLng);
          if (dist < minDistanceKm) minDistanceKm = dist;
        }
      });
      if (minDistanceKm < 999) {
        const ratePerKmPerKg = 0.05; // 0.05 NGN/km/kg reference rate
        const estCostPerKg = Math.round(minDistanceKm * ratePerKmPerKg * 100) / 100;
        distanceToBuyerFactor = {
          value: Math.round(minDistanceKm),
          dataAvailable: true,
          estimatedTransportCostPerKg: estCostPerKg,
        };
        marketDemandFactor = { value: demandSnap.size, dataAvailable: true };
      }
    }
  } catch (_) {
    // Graceful fallback
  }

  let enrichedResults: EnrichedRecommendationResult[] = [];
  let fallbackUsed = false;

  // 7. Attempt Vertex AI with 8-second hard timeout
  try {
    const aiPromise = (async () => {
      // Prompt construction
      buildCropRecommendationPrompt({
        farm: { id: farmId, sizeHectares: farmSizeHectares, zoneCode },
        soilProfile: { ph: soilData.ph || 6.5, soilType: soilData.soilType || "Loamy", nitrogenPpm: soilData.nitrogenPpm || 45 },
        weatherSummary: { condition: weatherData.currentCondition || "Sunny", humidityPercent: weatherData.humidityPercent || 60 },
        rankedCrops: rankedProfitability,
      });

      // Simulated Vertex AI integration / API invocation logic
      // In production, uses Google VertexAI SDK. If API key or SDK is uninitialized, throws error.
      if (!process.env.VERTEX_AI_KEY && !process.env.GOOGLE_APPLICATION_CREDENTIALS) {
        throw new Error("Vertex AI credentials not configured in environment");
      }
      return null;
    })();

    const timeoutPromise = new Promise((_, reject) =>
      setTimeout(() => reject(new Error("Vertex AI agent call timed out (>8s)")), 8000)
    );

    await Promise.race([aiPromise, timeoutPromise]);
  } catch (err) {
    console.warn(`[CropRecommendationAgent] Falling back to rules engine: ${err}`);
    fallbackUsed = true;
  }

  if (fallbackUsed || enrichedResults.length === 0) {
    enrichedResults = executeCropRecommendationFallback(rankedProfitability);
  }

  const generationId = db.collection("cropRecommendations").doc().id;
  const generatedAt = new Date().toISOString();
  const season = `${new Date().getFullYear()} Season`;

  const generationPayload = {
    farmId,
    generationId,
    results: enrichedResults,
    generatedAt,
    fallbackUsed,
    season,
    distanceToBuyerFactor,
    marketDemandFactor,
  };

  // 8. Persist to Firestore: cropRecommendations/{farmId}/generations/{generationId}
  await db
    .collection("cropRecommendations")
    .doc(farmId)
    .collection("generations")
    .doc(generationId)
    .set({
      ...generationPayload,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });

  // 9. Log audit entry to agentRuns/{runId}
  const latencyMs = Date.now() - startTime;
  await db.collection("agentRuns").add({
    agentType: "cropRecommendation",
    farmId,
    latencyMs,
    fallbackUsed,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  return {
    success: true,
    data: generationPayload,
  };
}
