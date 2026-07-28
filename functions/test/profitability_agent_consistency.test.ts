// QYENOS — Cross-Agent Profitability Mathematical Consistency Test (Loop 229 & 240)
// Asserts that Crop Recommendation Agent and Profitability Agent produce
// IDENTICAL underlying revenue, cost, ROI, and risk figures for equivalent inputs.

import { test } from "node:test";
import assert from "node:assert/strict";
import { calculateProfitability } from "../src/agents/profitabilityCalculator";
import { profitabilityAgentHandler } from "../src/agents/profitabilityAgentHandler";

test("CROSS-AGENT CONSISTENCY TEST: Crop Recommendation vs Profitability Agent", async (t) => {
  await t.test("Both agents produce identical ROI, revenue, cost, and risk for equivalent inputs", async () => {
    const cropInput = {
      id: "maize",
      name: "Maize",
      typicalYieldPerHectare: 2500,
      typicalInputCostPerHectare: 85000,
      waterRequirement: "medium" as const,
      soilPhMin: 5.5,
      soilPhMax: 7.5,
    };

    const farmSizeHectares = 2.5;

    // Direct ProfitabilityCalculator call (as used by Crop Recommendation Agent)
    const directResult = calculateProfitability({
      crop: cropInput,
      farmSizeHectares,
      soilPh: 6.5,
      waterAvailability: "medium",
    });

    // Profitability Agent invocation
    const agentResult = await profitabilityAgentHandler({
      crop: cropInput,
      farmSizeHectares,
      soilPh: 6.5,
      waterAvailability: "medium",
    });

    // Assert absolute mathematical identity
    assert.equal(agentResult.cropId, directResult.cropId, "Crop IDs must match");
    assert.equal(agentResult.expectedRevenue, directResult.expectedRevenue, "Expected revenue must be identical");
    assert.equal(agentResult.expectedCost, directResult.expectedCost, "Expected cost must be identical");
    assert.equal(agentResult.roi, directResult.roi, "ROI must be identical");
    assert.equal(agentResult.riskScore, directResult.riskScore, "Risk score must be identical");
    assert.equal(agentResult.insufficientData, directResult.insufficientData, "Data sufficiency status must match");
  });
});
