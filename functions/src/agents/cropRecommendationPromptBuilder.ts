/**
 * QYENOS — Crop Recommendation Agent Prompt Builder (Loop 150)
 * Constructs system prompts and structured output schemas for Vertex AI / Gemini.
 */

import { ProfitabilityResult } from "./profitabilityCalculator";

export interface CropRecommendationContext {
  farm: {
    id: string;
    sizeHectares: number;
    zoneCode: string;
  };
  soilProfile: {
    ph: number;
    soilType: string;
    nitrogenPpm: number;
  };
  weatherSummary: {
    condition: string;
    humidityPercent: number;
  };
  rankedCrops: ProfitabilityResult[];
}

export function buildCropRecommendationPrompt(ctx: CropRecommendationContext): {
  systemPrompt: string;
  userPrompt: string;
  functionSchema: object;
} {
  const systemPrompt = `You are an expert agricultural AI advisor for smallholder farmers in Nigeria.
Your role is to analyze a farm's soil, weather, zone, and profitability data to provide honest, practical crop recommendations.

CRITICAL SAFETY & OPERATIONAL INSTRUCTION RULES:
1. Provide recommendations based ONLY on the structured context provided. Never invent yield numbers, market prices, or demand signals.
2. Every output must be constructive, agricultural-only guidance. Do NOT provide financial investment guarantees, medical advice, or legal opinion.
3. Distance to buyer and live buyer demand data are NOT currently available. You MUST NOT claim distance-to-buyer or live buyer demand were evaluated in your rationale.
4. If critical soil or weather data is missing, flag this limitation clearly in the rationale — never assume or hallucinate plausible default values as fact.
5. Always emphasize that agricultural yields depend on management practices and weather variability.`;

  const userPrompt = `Analyze the following farm context and supply rationales for each crop:
Farm ID: ${ctx.farm.id}
Farm Size: ${ctx.farm.sizeHectares} Hectares
Agro-ecological Zone: ${ctx.farm.zoneCode}
Soil Profile: pH ${ctx.soilProfile.ph}, Type ${ctx.soilProfile.soilType}, Nitrogen ${ctx.soilProfile.nitrogenPpm} ppm
Weather: ${ctx.weatherSummary.condition}, Humidity ${ctx.weatherSummary.humidityPercent}%

Ranked Crops & Profitability:
${JSON.stringify(ctx.rankedCrops, null, 2)}

Provide structured rationales explaining WHY each crop is ordered in its position.`;

  const functionSchema = {
    name: 'provide_crop_recommendations',
    description: 'Provides structured AI rationale and key factors for pre-ranked crops.',
    parameters: {
      type: 'OBJECT',
      properties: {
        recommendations: {
          type: 'ARRAY',
          items: {
            type: 'OBJECT',
            properties: {
              cropId: { type: 'STRING' },
              rationale: { type: 'STRING', description: 'Clear natural language explanation for the recommendation' },
              keyFactors: {
                type: 'ARRAY',
                items: { type: 'STRING' },
                description: '3 bullet points summarizing soil fit, ROI, or climate fit'
              }
            },
            required: ['cropId', 'rationale', 'keyFactors']
          }
        }
      },
      required: ['recommendations']
    }
  };

  return { systemPrompt, userPrompt, functionSchema };
}
