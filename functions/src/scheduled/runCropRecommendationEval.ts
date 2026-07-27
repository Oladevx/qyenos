/**
 * QYENOS — Nightly Crop Recommendation Eval Regression Job (Loop 170)
 * Scheduled Cloud Function running synthetic eval cases to monitor recommendation quality and stability.
 */

import * as functions from "firebase-functions";
import * as admin from "firebase-admin";
import { cropRecommendationAgentHandler } from "../agents/cropRecommendationAgent";

export interface EvalCase {
  caseId: string;
  scenario: {
    soilProfile: { ph: number; soilType: string; nitrogenPpm: number };
    weatherSnapshot: { condition: string; humidityPercent: number; windKph: number };
    zoneCode: string;
    farmSizeHectares: number;
  };
  acceptableTopCrops: string[];
  curatedBy: string;
  curatedAt: string;
}

export const runCropRecommendationEval = functions.pubsub
  .schedule("0 2 * * *") // Runs 2:00 AM daily
  .timeZone("Africa/Lagos")
  .onRun(async (context) => {
    const db = admin.firestore();
    console.log("[Loop 170] Starting Nightly Crop Recommendation Quality & Stability Eval...");

    const evalSnapshot = await db.collection("evalDatasets").doc("cropRecommendation").collection("cases").get();
    if (evalSnapshot.empty) {
      console.log("[Loop 170] No eval dataset cases found in evalDatasets/cropRecommendation/cases.");
      return null;
    }

    let totalCases = 0;
    let passedCases = 0;
    const flaggedCases: Array<{ caseId: string; actualTopCrops: string[]; expectedTopCrops: string[] }> = [];
    const errorCases: Array<{ caseId: string; error: string }> = [];

    for (const caseDoc of evalSnapshot.docs) {
      totalCases++;
      const evalCase = caseDoc.data() as EvalCase;
      const caseId = caseDoc.id;

      try {
        // Execute crop recommendation logic for synthetic farm scenario
        const result = await cropRecommendationAgentHandler(`eval_synthetic_${caseId}`, db);

        if (!result.success || !result.data || !result.data.results) {
          errorCases.push({ caseId, error: result.error || result.message || "Execution returned no data" });
          continue;
        }

        const actualTopCrops: string[] = result.data.results.slice(0, 3).map((r: any) => r.cropId);
        const acceptableSet = new Set(evalCase.acceptableTopCrops || []);

        const hasOverlap = actualTopCrops.some((cropId) => acceptableSet.has(cropId));

        if (hasOverlap) {
          passedCases++;
        } else {
          flaggedCases.push({
            caseId,
            actualTopCrops,
            expectedTopCrops: evalCase.acceptableTopCrops || [],
          });
        }
      } catch (err: any) {
        errorCases.push({ caseId, error: err.message || String(err) });
      }
    }

    const runDate = new Date().toISOString().split("T")[0];
    const summaryDoc = {
      runDate,
      totalCases,
      passedCases,
      flaggedCount: flaggedCases.length,
      errorCount: errorCases.length,
      flaggedCases,
      errorCases,
      runAt: admin.firestore.FieldValue.serverTimestamp(),
    };

    await db.collection("evalResults").doc("cropRecommendation").collection("runs").doc(runDate).set(summaryDoc);

    console.log(`[Loop 170] Nightly Eval Complete: ${passedCases}/${totalCases} passed, ${flaggedCases.length} flagged, ${errorCases.length} errored.`);
    return null;
  });
