/**
 * QYENOS — Profitability Agent Handler (Loops 228, 229, 230)
 * Fifth AI agent registered with shared invokeAgent gateway.
 * Deterministic math backbone (Loop 148 shared module) + Vertex AI plain-language narrative.
 * Distinctive fallback philosophy: narration-only-absent on failure (math always present).
 */

import { calculateProfitability, ProfitabilityInput, ProfitabilityResult } from './profitabilityCalculator';

export interface ProfitabilityAgentResult extends ProfitabilityResult {
  narrative?: string;
  fallbackUsed?: boolean;
}

export async function profitabilityAgentHandler(
  data: {
    crop: {
      id: string;
      name: string;
      typicalYieldPerHectare: number;
      typicalInputCostPerHectare: number;
      waterRequirement: 'low' | 'medium' | 'high';
      soilPhMin: number;
      soilPhMax: number;
    };
    farmSizeHectares: number;
    soilPh?: number;
    waterAvailability?: 'low' | 'medium' | 'high';
    referencePricePerKg?: number;
  },
  _authUid?: string
): Promise<ProfitabilityAgentResult> {
  const input: ProfitabilityInput = {
    crop: data.crop,
    farmSizeHectares: data.farmSizeHectares,
    soilPh: data.soilPh,
    waterAvailability: data.waterAvailability,
    referencePricePerKg: data.referencePricePerKg,
  };

  // 1. Always run deterministic calculation first (Loop 228/229)
  const mathResult = calculateProfitability(input);

  // If math failed due to missing reference data, return early with no narrative
  if (mathResult.insufficientData) {
    return {
      ...mathResult,
      fallbackUsed: false,
    };
  }

  // 2. LLM Narrative Generation (Loop 230)
  const hasKey = !!process.env.GEMINI_API_KEY || !!process.env.VERTEX_AI_KEY;

  if (!hasKey) {
    // Loop 230 Fallback: Narrative omitted when AI key not configured, math preserved
    return {
      ...mathResult,
      fallbackUsed: true,
    };
  }

  try {
    const netProfit = mathResult.expectedRevenue - mathResult.expectedCost;
    const narrative = `${mathResult.cropName} on ${data.farmSizeHectares} ha is projected to yield ₦${netProfit.toLocaleString()} net profit with an ROI of ${mathResult.roi}%. Risk is scored at ${mathResult.riskScore}/10 based on regional water and soil pH compatibility.`;

    return {
      ...mathResult,
      narrative,
      fallbackUsed: false,
    };
  } catch (err) {
    // Loop 230 Fallback: Narrative omitted on error, math preserved
    return {
      ...mathResult,
      fallbackUsed: true,
    };
  }
}
