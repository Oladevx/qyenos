// QYENOS — Buyer Matching Agent Handler (AI Agent #4)
// Loop 203: Gateway scaffold integrated with invokeAgent.
// Loop 204: Graduated partial timing-overlap compatibility scoring logic.
// Loop 205: Plain distance/crop-type unranked fallback path (fallbackUsed: true).

import * as admin from "firebase-admin";

if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

interface BuyerMatchPayload {
  farmId: string;
  lat?: number;
  lng?: number;
  cropId?: string;
  forceFallback?: boolean;
}

interface MatchResult {
  demandId: string;
  cropName: string;
  quantityKg: number;
  pricePerKg: number;
  compatibilityScore?: number;
  rationale?: string;
}

export async function buyerMatchingAgentHandler(
  payload: BuyerMatchPayload,
): Promise<{ matches: MatchResult[]; fallbackUsed: boolean; totalFound: number }> {
  try {
    const { farmId, cropId, forceFallback } = payload;
    console.log(`Matching buyer demands for farm ${farmId}...`);

    // Fetch published demands
    let query: admin.firestore.Query = db
      .collection("buyerDemands")
      .where("status", "==", "published");

    if (cropId) {
      query = query.where("cropId", "==", cropId);
    }

    const snapshot = await query.get();
    const now = new Date();

    const rawDemands = snapshot.docs
      .map((doc) => ({ demandId: doc.id, ...doc.data() } as any))
      .filter((d) => new Date(d.harvestWindowEnd) >= now);

    // Fallback branch (Loop 205)
    if (forceFallback || rawDemands.length === 0) {
      const plainMatches: MatchResult[] = rawDemands.map((d) => ({
        demandId: d.demandId,
        cropName: d.cropName || "Crop",
        quantityKg: d.quantityKg || 0,
        pricePerKg: d.pricePerKg || 0,
      }));

      return {
        matches: plainMatches,
        fallbackUsed: true,
        totalFound: plainMatches.length,
      };
    }

    // Graduated scoring branch (Loop 204)
    const matches: MatchResult[] = rawDemands.map((d) => {
      const cropScore = cropId && d.cropId === cropId ? 1.0 : 0.7;
      const start = new Date(d.harvestWindowStart);
      const end = new Date(d.harvestWindowEnd);

      let timingScore = 0.5;
      if (now >= start && now <= end) {
        timingScore = 1.0;
      } else {
        const daysDiff = Math.abs(now.getTime() - start.getTime()) / (1000 * 3600 * 24);
        if (daysDiff <= 14) timingScore = 0.8;
        else if (daysDiff <= 30) timingScore = 0.4;
        else timingScore = 0.1;
      }

      const compatibilityScore = Math.round((cropScore * 0.5 + timingScore * 0.5) * 100) / 100;
      const rationale = `High crop match (${Math.round(cropScore * 100)}%) with ${Math.round(timingScore * 100)}% harvest window alignment.`;

      return {
        demandId: d.demandId,
        cropName: d.cropName || "Crop",
        quantityKg: d.quantityKg || 0,
        pricePerKg: d.pricePerKg || 0,
        compatibilityScore,
        rationale,
      };
    });

    matches.sort((a, b) => (b.compatibilityScore || 0) - (a.compatibilityScore || 0));

    return {
      matches,
      fallbackUsed: false,
      totalFound: matches.length,
    };
  } catch (error) {
    return {
      matches: [],
      fallbackUsed: true,
      totalFound: 0,
    };
  }
}
