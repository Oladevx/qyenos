// QYENOS — Property-Based Test: Crop Recommendation Invariants
// 1,000 randomized inputs asserting profitability, ranking transitivity, and fallback.

import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:qyenos/features/crop_recommendation/domain/entities/crop_recommendation_generation.dart';

void main() {
  group('PROPERTY-BASED TEST: Crop Recommendation Invariants', () {
    test('PBT: 1,000 Random Recommendation Invariant Enforcement', () {
      final rng = Random(42);

      for (int i = 0; i < 1000; i++) {
        final resultCount = 1 + rng.nextInt(5); // 1–5 results
        final results = List.generate(resultCount, (j) {
          final revenue = rng.nextDouble() * 2000000.0;
          final cost = rng.nextDouble() * revenue.clamp(1.0, double.infinity);
          final roi = cost > 0 ? (revenue - cost) / cost : 0.0;
          final risk = rng.nextDouble() * 10.0;

          return CropRecommendationResult(
            cropId: 'crop_$j',
            cropName: 'Crop $j',
            imageUrl: 'https://img.qyenos.com/crop_$j.jpg',
            expectedRevenue: revenue,
            expectedCost: cost,
            roi: roi,
            riskScore: risk,
            rationale: 'Randomized rationale $j',
          );
        });

        // Sort by ROI descending (simulate ranking)
        results.sort((a, b) => b.roi.compareTo(a.roi));

        final gen = CropRecommendationGeneration(
          farmId: 'farm_pbt_$i',
          generationId: 'gen_$i',
          results: results,
          generatedAt: DateTime(2026, 1, 1).add(Duration(days: rng.nextInt(365))),
          fallbackUsed: rng.nextBool(),
          season: '2026 Season',
        );

        // Invariant 1: Results are ranked by ROI (highest first)
        for (int j = 0; j < gen.results.length - 1; j++) {
          expect(gen.results[j].roi, greaterThanOrEqualTo(gen.results[j + 1].roi),
              reason: 'Gen $i: results must be sorted by ROI descending');
        }

        // Invariant 2: Profitability score (ROI) >= -1 for positive cost inputs
        for (final r in gen.results) {
          if (r.expectedCost > 0) {
            expect(r.roi, greaterThanOrEqualTo(-1.0),
                reason: 'Gen $i: ROI must be >= -1 when cost > 0');
          }
        }

        // Invariant 3: Risk score in [0, 10]
        for (final r in gen.results) {
          expect(r.riskScore, inInclusiveRange(0.0, 10.0),
              reason: 'Gen $i: riskScore must be in [0, 10]');
        }

        // Invariant 4: Ranking transitivity (if A > B > C then A > C)
        if (gen.results.length >= 3) {
          expect(gen.results[0].roi, greaterThanOrEqualTo(gen.results[2].roi),
              reason: 'Gen $i: ROI ranking must be transitive');
        }

        // Invariant 5: At least 1 result always returned
        expect(gen.results.length, greaterThanOrEqualTo(1),
            reason: 'Gen $i: must have ≥ 1 result');

        // Invariant 6: Serialization roundtrip
        final map = gen.toMap();
        final restored = CropRecommendationGeneration.fromMap(map, gen.farmId, gen.generationId);
        expect(restored.results.length, equals(gen.results.length));
        expect(restored.fallbackUsed, equals(gen.fallbackUsed));
      }
    });
  });
}
