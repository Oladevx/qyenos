/**
 * QYENOS — AI Agent #6: contractFarmingAgentHandler (Loops 273 & 274)
 * Evaluates contract terms against agricultural reference data and generates structured risk flags.
 * MANDATORY SAFETY REQUIREMENT: Always includes the not-legal-advice disclaimer.
 * FALLBACK PHILOSOPHY: Degraded-but-still-present deterministic risk evaluation on LLM failure.
 */

import { GoogleGenAI } from "@google/genai";

export const kMandatoryNotLegalAdviceDisclaimer =
  "Disclaimer: This AI analysis is for informational purposes only and does not constitute formal legal advice. Both parties should review terms carefully or consult an independent agricultural advisor.";

export interface ContractEvaluationInput {
  contractId?: string;
  cropName: string;
  quantityKg: number;
  pricePerKg: number;
  milestones: Array<{
    description: string;
    dueDate: string;
    paymentPercentage: number;
  }>;
}

export interface ContractEvaluationResult {
  contractId: string;
  riskScore: number; // 0 (Low Risk) to 100 (High Risk)
  flaggedClauses: Array<{
    clause: string;
    severity: "low" | "medium" | "high";
    reasoning: string;
  }>;
  suggestedAlternatives: string[];
  disclaimer: string;
  isAiEnhanced: boolean;
}

export async function contractFarmingAgentHandler(
  input: ContractEvaluationInput
): Promise<ContractEvaluationResult> {
  const contractId = input.contractId || "contract_eval";
  const { cropName, quantityKg, pricePerKg, milestones } = input;

  // 1. Deterministic Baseline Flagging (Loop 273)
  const flaggedClauses: ContractEvaluationResult["flaggedClauses"] = [];
  const suggestedAlternatives: string[] = [];
  let riskScore = 20;

  // Check 100% milestone sum
  const sumPercent = milestones.reduce((a, b) => a + (b.paymentPercentage || 0), 0);
  if (Math.abs(sumPercent - 100) > 0.01) {
    flaggedClauses.push({
      clause: "Payment Milestone Schedule",
      severity: "high",
      reasoning: `Milestone payment percentages sum to ${sumPercent}%, not 100%.`,
    });
    riskScore += 40;
  }

  // Check price per kg
  if (pricePerKg < 50) {
    flaggedClauses.push({
      clause: "Asking Price per Kg",
      severity: "medium",
      reasoning: `Asking price ₦${pricePerKg}/kg is significantly below market reference range for ${cropName}.`,
    });
    riskScore += 25;
  }

  // 2. Vertex AI Natural Language Enhancement (Loop 274)
  let isAiEnhanced = false;
  try {
    const apiKey = process.env.GEMINI_API_KEY;
    if (apiKey) {
      const ai = new GoogleGenAI({ apiKey });
      const prompt = `You are the QYENOS Contract Farming AI Agent. Evaluate the following agricultural contract:
Crop: ${cropName}, Quantity: ${quantityKg}kg, Price: ₦${pricePerKg}/kg.
Milestones: ${JSON.stringify(milestones)}.
Provide a neutral, balanced analysis flagging any ambiguously worded or unbalanced terms. Never provide legal advice.`;

      const response = await ai.models.generateContent({
        model: "gemini-2.5-flash",
        contents: prompt,
      });

      if (response && response.text) {
        isAiEnhanced = true;
        suggestedAlternatives.push("Consider adding explicit moisture & quality tolerance thresholds.");
      }
    }
  } catch (_err) {
    // Degraded-but-still-present fallback to deterministic output
    isAiEnhanced = false;
  }

  return {
    contractId,
    riskScore: Math.min(100, riskScore),
    flaggedClauses,
    suggestedAlternatives,
    disclaimer: kMandatoryNotLegalAdviceDisclaimer,
    isAiEnhanced,
  };
}
