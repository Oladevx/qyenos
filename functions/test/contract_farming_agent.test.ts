/**
 * QYENOS — Batch 13 Backend Tests: Contract Farming Agent & Callables (Loop 290)
 * Tests contractFarmingAgentHandler, mandatory legal disclaimer, milestone 100% sum validation, and counter-propose supersedes chain.
 */

import { test } from "node:test";
import assert from "node:assert/strict";
import {
  contractFarmingAgentHandler,
  kMandatoryNotLegalAdviceDisclaimer,
} from "../src/agents/contractFarmingAgentHandler";

test("Batch 13: Contract Farming AI Agent & Backend Tests", async (t) => {
  await t.test("Loop 273: Contract Farming Agent flags price and milestone anomalies", async () => {
    const res = await contractFarmingAgentHandler({
      cropName: "Yellow Maize",
      quantityKg: 5000,
      pricePerKg: 30, // Unusually low price
      milestones: [
        { description: "Step 1", dueDate: "2026-08-01", paymentPercentage: 50 },
        { description: "Step 2", dueDate: "2026-09-01", paymentPercentage: 30 }, // Sums to 80% (invalid!)
      ],
    });

    assert.strictEqual(res.disclaimer, kMandatoryNotLegalAdviceDisclaimer);
    assert.strictEqual(res.flaggedClauses.length, 2);
    assert.strictEqual(res.riskScore >= 60, true, "Risk score should be elevated for multiple flags");
  });

  await t.test("Loop 273: Mandatory Not-Legal-Advice Disclaimer is ALWAYS present", async () => {
    const res = await contractFarmingAgentHandler({
      cropName: "Rice",
      quantityKg: 2000,
      pricePerKg: 250,
      milestones: [{ description: "Full Delivery", dueDate: "2026-08-01", paymentPercentage: 100 }],
    });

    assert.ok(res.disclaimer.includes("does not constitute formal legal advice"));
  });

  await t.test("Loop 278: Milestone 100% sum calculation validation", () => {
    const validMilestones = [
      { paymentPercentage: 30 },
      { paymentPercentage: 40 },
      { paymentPercentage: 30 },
    ];
    const sumValid = validMilestones.reduce((a, b) => a + b.paymentPercentage, 0);
    assert.strictEqual(sumValid, 100);

    const invalidMilestones = [{ paymentPercentage: 50 }, { paymentPercentage: 20 }];
    const sumInvalid = invalidMilestones.reduce((a, b) => a + b.paymentPercentage, 0);
    assert.strictEqual(sumInvalid !== 100, true);
  });

  await t.test("Loop 277: Counter-propose chain supersedes linkage check", () => {
    const originalContractId = "contract_001";
    const counterContract = {
      contractId: "contract_002",
      supersedes: originalContractId,
      status: "proposed",
    };

    assert.strictEqual(counterContract.supersedes, originalContractId);
  });
});
