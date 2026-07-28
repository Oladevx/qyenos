/**
 * QYENOS — Shared Agent Gateway & Circuit Breaker (Loops 128, 149, 174, 203)
 * Central invokeAgent callable gateway routing requests to specific agent handlers,
 * tracking latency, and enforcing automated per-agentType circuit breakers.
 * Serves Crop Recommendation (#2), Weather (#1), and Buyer Matching (#4) agents.
 */

import * as functions from "firebase-functions";
import * as admin from "firebase-admin";
import { cropRecommendationAgentHandler } from "../agents/cropRecommendationAgent";
import { executeCropRecommendationFallback } from "../agents/cropRecommendationFallback";
import { calculateProfitability } from "../agents/profitabilityCalculator";
import { buyerMatchingAgentHandler } from "../agents/buyerMatchingAgentHandler";
import { profitabilityAgentHandler } from "../agents/profitabilityAgentHandler";
import { contractFarmingAgentHandler } from "../agents/contractFarmingAgentHandler";

const CIRCUIT_BREAKER_WINDOW_MS = 5 * 60 * 1000; // 5 minutes
const CIRCUIT_BREAKER_COOLDOWN_MS = 10 * 60 * 1000; // 10 minutes
const CIRCUIT_BREAKER_ERROR_THRESHOLD = 5;

export const invokeAgent = functions.https.onCall(async (request) => {
  if (!request.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "Authentication required to invoke AI agents."
    );
  }

  const { agentType, payload } = request.data || {};
  if (!agentType || !payload || !payload.farmId) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "agentType and payload.farmId are required."
    );
  }

  const db = admin.firestore();
  const breakerRef = db.collection("agentCircuitBreakerState").doc(agentType);

  // 1. Check Circuit Breaker Status
  const breakerDoc = await breakerRef.get();
  let breakerState: { state: "closed" | "open"; openedAt: number | null; errorCountInWindow: number; windowStart: number } = {
    state: "closed",
    openedAt: null,
    errorCountInWindow: 0,
    windowStart: Date.now(),
  };

  if (breakerDoc.exists) {
    breakerState = breakerDoc.data() as any;
  }

  const now = Date.now();

  // Check if cooldown has elapsed → Reset Breaker
  if (breakerState.state === "open" && breakerState.openedAt && now - breakerState.openedAt > CIRCUIT_BREAKER_COOLDOWN_MS) {
    breakerState = {
      state: "closed",
      openedAt: null,
      errorCountInWindow: 0,
      windowStart: now,
    };
    await breakerRef.set(breakerState);
  }

  // 2. Open Breaker Short-Circuit Handling
  if (breakerState.state === "open") {
    console.warn(`[CircuitBreaker] Short-circuiting ${agentType} call to fallback due to open breaker.`);
    if (agentType === "cropRecommendation") {
      const cropsSnapshot = await db.collection("crops").get();
      const crops = cropsSnapshot.empty
        ? [
            { id: "maize", name: "Maize", typicalYieldPerHectare: 2500, typicalInputCostPerHectare: 85000, waterRequirement: "medium", soilPhMin: 5.5, soilPhMax: 7.5 },
            { id: "rice", name: "Rice", typicalYieldPerHectare: 2800, typicalInputCostPerHectare: 120000, waterRequirement: "high", soilPhMin: 5.5, soilPhMax: 7.0 },
          ]
        : cropsSnapshot.docs.map((doc) => ({ id: doc.id, ...doc.data() }));

      const calcResults = crops.map((crop: any) =>
        calculateProfitability({ crop, farmSizeHectares: 1.0 })
      );
      const fallbackResults = executeCropRecommendationFallback(calcResults);

      await db.collection("agentRuns").add({
        agentType,
        farmId: payload.farmId,
        latencyMs: 0,
        fallbackUsed: true,
        circuitBreakerTrip: true,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      return {
        success: true,
        data: {
          farmId: payload.farmId,
          results: fallbackResults,
          fallbackUsed: true,
          season: `${new Date().getFullYear()} Season`,
        },
      };
    } else if (agentType === "buyerMatching") {
      const fallbackRes = await buyerMatchingAgentHandler({ ...payload, forceFallback: true });
      return {
        success: true,
        data: fallbackRes,
      };
    }
  }

  // 3. Normal Execution Path
  try {
    if (agentType === "cropRecommendation") {
      const response = await cropRecommendationAgentHandler(payload.farmId, db);
      return response;
    } else if (agentType === "buyerMatching") {
      const response = await buyerMatchingAgentHandler(payload);
      return {
        success: true,
        data: response,
      };
    } else if (agentType === "profitability") {
      const response = await profitabilityAgentHandler(payload, request.auth.uid);
      return {
        success: true,
        data: response,
      };
    } else if (agentType === "contractFarming") {
      const response = await contractFarmingAgentHandler(payload);
      return {
        success: true,
        data: response,
      };
    } else {
      throw new functions.https.HttpsError("unimplemented", `Agent type ${agentType} is not supported.`);
    }
  } catch (err: any) {
    // Record error in Breaker Window
    let errorCount = breakerState.errorCountInWindow + 1;
    let windowStart = breakerState.windowStart;

    if (now - windowStart > CIRCUIT_BREAKER_WINDOW_MS) {
      windowStart = now;
      errorCount = 1;
    }

    const shouldTrip = errorCount >= CIRCUIT_BREAKER_ERROR_THRESHOLD;
    await breakerRef.set({
      state: shouldTrip ? "open" : "closed",
      openedAt: shouldTrip ? now : null,
      errorCountInWindow: errorCount,
      windowStart,
    });

    throw new functions.https.HttpsError("internal", `Agent execution failed: ${err.message || err}`);
  }
});
