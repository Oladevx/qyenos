/**
 * QYENOS — Crop Profitability Calculator (Loop 148)
 * Pure deterministic calculation engine for revenue, cost, ROI, and risk scoring.
 * Built server-side in TypeScript as the backbone for the Crop Recommendation Agent.
 */

export interface CropReferenceInput {
  id: string;
  name: string;
  typicalYieldPerHectare: number;     // kg/ha
  typicalInputCostPerHectare: number; // NGN/ha
  waterRequirement: 'low' | 'medium' | 'high';
  soilPhMin: number;
  soilPhMax: number;
}

export interface ProfitabilityInput {
  crop: CropReferenceInput;
  farmSizeHectares: number;
  soilPh?: number;
  waterAvailability?: 'low' | 'medium' | 'high';
  referencePricePerKg?: number; // Optional real-time price override
}

export interface ProfitabilityResult {
  cropId: string;
  cropName: string;
  expectedRevenue: number;    // NGN
  expectedCost: number;       // NGN
  roi: number;                // percentage (revenue - cost) / cost * 100
  riskScore: number;          // 1–10 (1 = low risk, 10 = high risk)
  breakdown: Array<{ label: string; amount: number }>;
  insufficientData: boolean;
  insufficientDataReason?: string;
}

/**
 * Static fallback reference market prices in NGN per kg.
 */
export const STATIC_REFERENCE_PRICES_NGN_PER_KG: Record<string, number> = {
  maize: 180,
  rice: 380,
  cassava: 85,
  yam: 250,
  sorghum: 160,
  groundnut: 450,
  cowpea: 520,
  tomato: 220,
};

/**
 * Calculates deterministic crop profitability and risk heuristic.
 */
export function calculateProfitability(input: ProfitabilityInput): ProfitabilityResult {
  const { crop, farmSizeHectares, soilPh = 6.5, waterAvailability = 'medium', referencePricePerKg } = input;

  // Safety Edge Case Guard (Loop 148 acceptance criteria):
  // Incomplete/zero reference data must fail gracefully with an explicit insufficientData result.
  if (
    !crop ||
    !crop.typicalYieldPerHectare ||
    crop.typicalYieldPerHectare <= 0 ||
    !crop.typicalInputCostPerHectare ||
    crop.typicalInputCostPerHectare <= 0
  ) {
    return {
      cropId: crop?.id || 'unknown',
      cropName: crop?.name || 'Unknown Crop',
      expectedRevenue: 0,
      expectedCost: 0,
      roi: 0,
      riskScore: 9,
      breakdown: [],
      insufficientData: true,
      insufficientDataReason: 'Insufficient reference yield or cost data for calculation',
    };
  }

  const effectivePricePerKg =
    referencePricePerKg && referencePricePerKg > 0
      ? referencePricePerKg
      : STATIC_REFERENCE_PRICES_NGN_PER_KG[crop.id.toLowerCase()] || 200;

  const totalYieldKg = crop.typicalYieldPerHectare * farmSizeHectares;
  const expectedRevenue = totalYieldKg * effectivePricePerKg;
  const expectedCost = crop.typicalInputCostPerHectare * farmSizeHectares;
  const netProfit = expectedRevenue - expectedCost;

  // ROI Percentage
  const roi = (netProfit / expectedCost) * 100;

  // Risk Score Heuristic (1–10 scale)
  let riskScore = 5; // Baseline medium risk

  // Water mismatch penalty
  if (crop.waterRequirement === 'high' && waterAvailability === 'low') {
    riskScore += 3;
  } else if (crop.waterRequirement === 'high' && waterAvailability === 'medium') {
    riskScore += 1;
  } else if (crop.waterRequirement === 'low' && waterAvailability === 'low') {
    riskScore -= 1; // Good fit for dry zones
  }

  // Soil pH mismatch penalty
  if (soilPh < crop.soilPhMin || soilPh > crop.soilPhMax) {
    riskScore += 2;
  } else {
    riskScore -= 1; // Good pH fit bonus
  }

  // Clamp risk score to [1, 10]
  riskScore = Math.max(1, Math.min(10, riskScore));

  const breakdown = [
    { label: 'Estimated Produce Yield (kg)', amount: Math.round(totalYieldKg) },
    { label: 'Market Reference Price (NGN/kg)', amount: effectivePricePerKg },
    { label: 'Total Expected Revenue (NGN)', amount: Math.round(expectedRevenue) },
    { label: 'Total Operating Input Cost (NGN)', amount: Math.round(expectedCost) },
    { label: 'Net Projected Profit (NGN)', amount: Math.round(netProfit) },
  ];

  return {
    cropId: crop.id,
    cropName: crop.name,
    expectedRevenue: Math.round(expectedRevenue),
    expectedCost: Math.round(expectedCost),
    roi: Math.round(roi * 10) / 10,
    riskScore,
    breakdown,
    insufficientData: false,
  };
}
