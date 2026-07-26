// QYENOS — Soil Domain Services: FertilizerRulesEngine
// Loop 135: Static rules-based fertilizer and soil amendment recommendation engine with general guidance disclaimer.

import 'package:qyenos/features/soil/domain/entities/soil_profile.dart';

class FertilizerRecommendation {
  const FertilizerRecommendation({
    required this.title,
    required this.description,
    required this.recommendedProduct,
  });

  final String title;
  final String description;
  final String recommendedProduct;
}

class FertilizerRulesEngine {
  static List<FertilizerRecommendation> generateRecommendations(SoilProfile soil) {
    final suggestions = <FertilizerRecommendation>[];

    // 1. Nitrogen Deficiency (< 40 ppm)
    if (soil.nitrogenPpm < 40.0) {
      suggestions.add(const FertilizerRecommendation(
        title: 'Nitrogen Deficiency Detected',
        description: 'Nitrogen is critical for leaf growth and vegetative vigor.',
        recommendedProduct: 'Consider Urea (46-0-0) or NPK 20-10-10 formulation.',
      ));
    }

    // 2. Phosphorus Deficiency (< 20 ppm)
    if (soil.phosphorusPpm < 20.0) {
      suggestions.add(const FertilizerRecommendation(
        title: 'Low Phosphorus Level',
        description: 'Phosphorus supports strong root formation and early flowering.',
        recommendedProduct: 'Consider Single Super Phosphate (SSP) or DAP (18-46-0).',
      ));
    }

    // 3. Potassium Deficiency (< 100 ppm)
    if (soil.potassiumPpm < 100.0) {
      suggestions.add(const FertilizerRecommendation(
        title: 'Potassium Deficient Soil',
        description: 'Potassium improves disease resistance and fruit/grain quality.',
        recommendedProduct: 'Consider Muriate of Potash (MOP / 0-0-60).',
      ));
    }

    // 4. Low pH Acidic Soil (< 5.8)
    if (soil.ph < 5.8) {
      suggestions.add(const FertilizerRecommendation(
        title: 'High Soil Acidity (Low pH)',
        description: 'Acidic soil restricts nutrient uptake by plant roots.',
        recommendedProduct: 'Apply Agricultural Lime (Dolomitic or Calcitic) to elevate pH.',
      ));
    }

    // Fallback if all metrics are in optimal range
    if (suggestions.isEmpty) {
      suggestions.add(const FertilizerRecommendation(
        title: 'Balanced Soil Nutrient Profile',
        description: 'Your soil exhibits healthy nutrient levels.',
        recommendedProduct: 'Maintain fertility with organic compost or balanced NPK 15-15-15.',
      ));
    }

    return suggestions;
  }
}
