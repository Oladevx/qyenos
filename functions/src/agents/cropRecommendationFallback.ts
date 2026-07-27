/**
 * QYENOS — Crop Recommendation Agent Fallback Rules Engine (Loop 152)
 * Formalized fallback path executed whenever Vertex AI times out (>8s), errors, or fails schema validation.
 */

import { ProfitabilityResult } from "./profitabilityCalculator";

export interface EnrichedRecommendationResult extends ProfitabilityResult {
  rationale: string | null;
  keyFactors: string[];
  fallbackUsed: boolean;
}

export function executeCropRecommendationFallback(
  rankedCrops: ProfitabilityResult[]
): EnrichedRecommendationResult[] {
  return rankedCrops.map((crop, index) => {
    const rankLabel = index === 0 ? 'Top recommendation' : `Ranked #${index + 1}`;
    const rationale = `${rankLabel} based on estimated ROI of ${crop.roi}% and risk score ${crop.riskScore}/10 from regional soil and weather data.`;

    const keyFactors = [
      `Estimated ROI: ${crop.roi}%`,
      `Risk Score: ${crop.riskScore}/10 (${crop.riskScore <= 4 ? 'Low' : crop.riskScore <= 7 ? 'Medium' : 'High'} risk)`,
      `Projected Net Revenue: ₦${crop.expectedRevenue.toLocaleString()} NGN`,
    ];

    return {
      ...crop,
      rationale,
      keyFactors,
      fallbackUsed: true,
    };
  });
}
