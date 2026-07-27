// QYENOS — Crop Recommendation Entities: CropRecommendationGeneration & Result
// Loop 154: Entities representing a persisted crop recommendation generation history.

class CropRecommendationResult {
  const CropRecommendationResult({
    required this.cropId,
    required this.cropName,
    required this.imageUrl,
    required this.expectedRevenue,
    required this.expectedCost,
    required this.roi,
    required this.riskScore,
    this.rationale,
    this.keyFactors = const [],
  });

  factory CropRecommendationResult.fromMap(Map<String, dynamic> map) {
    return CropRecommendationResult(
      cropId: map['cropId'] as String? ?? '',
      cropName: map['cropName'] as String? ?? 'Maize',
      imageUrl: map['imageUrl'] as String? ?? '',
      expectedRevenue: (map['expectedRevenue'] as num?)?.toDouble() ?? 0.0,
      expectedCost: (map['expectedCost'] as num?)?.toDouble() ?? 0.0,
      roi: (map['roi'] as num?)?.toDouble() ?? 0.0,
      riskScore: (map['riskScore'] as num?)?.toDouble() ?? 5.0,
      rationale: map['rationale'] as String?,
      keyFactors: (map['keyFactors'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }

  final String cropId;
  final String cropName;
  final String imageUrl;
  final double expectedRevenue;
  final double expectedCost;
  final double roi;
  final double riskScore;
  final String? rationale;
  final List<String> keyFactors;

  Map<String, dynamic> toMap() {
    return {
      'cropId': cropId,
      'cropName': cropName,
      'imageUrl': imageUrl,
      'expectedRevenue': expectedRevenue,
      'expectedCost': expectedCost,
      'roi': roi,
      'riskScore': riskScore,
      'rationale': rationale,
      'keyFactors': keyFactors,
    };
  }
}

class CropRecommendationGeneration {
  const CropRecommendationGeneration({
    required this.farmId,
    required this.generationId,
    required this.results,
    required this.generatedAt,
    required this.fallbackUsed,
    required this.season,
  });

  factory CropRecommendationGeneration.fromMap(
      Map<String, dynamic> map, String farmId, String generationId,
  ) {
    return CropRecommendationGeneration(
      farmId: farmId,
      generationId: generationId,
      results: (map['results'] as List<dynamic>?)
              ?.map(
                (item) => CropRecommendationResult.fromMap(
                  item as Map<String, dynamic>,
                ),
              )
              .toList() ??
          [],
      generatedAt: DateTime.tryParse(map['generatedAt'] as String? ?? '') ??
          DateTime.now(),
      fallbackUsed: map['fallbackUsed'] as bool? ?? false,
      season: map['season'] as String? ?? '2026 Wet Season',
    );
  }

  final String farmId;
  final String generationId;
  final List<CropRecommendationResult> results;
  final DateTime generatedAt;
  final bool fallbackUsed;
  final String season;

  Map<String, dynamic> toMap() {
    return {
      'farmId': farmId,
      'generationId': generationId,
      'results': results.map((r) => r.toMap()).toList(),
      'generatedAt': generatedAt.toIso8601String(),
      'fallbackUsed': fallbackUsed,
      'season': season,
    };
  }
}
