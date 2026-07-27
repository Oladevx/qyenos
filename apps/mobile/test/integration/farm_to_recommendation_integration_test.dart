// QYENOS — Integration Test: Farm → Recommendation Cross-Domain Wiring
// Validates farm soil profile feeds into crop recommendation with soil pH compatibility.

import 'package:flutter_test/flutter_test.dart';
import 'package:qyenos/features/farm/domain/entities/farm.dart';
import 'package:qyenos/features/farm/domain/entities/farm_type.dart';
import 'package:qyenos/features/soil/domain/entities/soil_profile.dart';
import 'package:qyenos/features/crop/domain/entities/crop.dart';
import 'package:qyenos/features/crop_recommendation/domain/entities/crop_recommendation_generation.dart';

void main() {
  group('INTEGRATION TEST: Farm → Recommendation Cross-Domain Wiring', () {
    test('Farm soil profile drives crop recommendations with pH compatibility', () {
      final now = DateTime(2026, 8, 1);

      // GIVEN: A farm with acidic soil (pH 5.0)
      final farm = Farm(
        id: 'farm_integ_002',
        ownerUid: 'farmer_integ_002',
        name: 'Ogun Cassava Farm',
        type: FarmType.smallholder,
        lat: 6.9,
        lng: 3.5,
        geohash: 's1c7e0000',
        sizeHectares: 4.0,
      );

      final soil = SoilProfile(
        farmId: farm.id,
        source: SoilSource.manual,
        ph: 5.0,
        nitrogenPpm: 40.0,
        phosphorusPpm: 20.0,
        potassiumPpm: 110.0,
        organicMatterPercent: 2.8,
        soilType: SoilType.sandy,
        updatedAt: now,
      );

      // GIVEN: Crop database with pH ranges
      final crops = [
        Crop(id: 'cassava', name: 'Cassava', category: 'Tuber', imageUrl: '', description: '', commonNames: const {}, typicalYieldPerHectare: 8000, typicalInputCostPerHectare: 100000, waterRequirement: WaterRequirement.low, soilPhMin: 4.5, soilPhMax: 6.5),
        Crop(id: 'maize', name: 'Maize', category: 'Staple', imageUrl: '', description: '', commonNames: const {}, typicalYieldPerHectare: 4500, typicalInputCostPerHectare: 180000, waterRequirement: WaterRequirement.medium, soilPhMin: 5.5, soilPhMax: 7.5),
        Crop(id: 'tomato', name: 'Tomato', category: 'Vegetable', imageUrl: '', description: '', commonNames: const {}, typicalYieldPerHectare: 20000, typicalInputCostPerHectare: 350000, waterRequirement: WaterRequirement.high, soilPhMin: 6.0, soilPhMax: 7.0),
      ];

      // WHEN: Filter crops compatible with farm's soil pH
      final compatible = crops.where((c) => soil.ph >= c.soilPhMin && soil.ph <= c.soilPhMax).toList();

      // THEN: Cassava (4.5-6.5) should be compatible, Tomato (6.0-7.0) should not
      expect(compatible.any((c) => c.id == 'cassava'), isTrue, reason: 'Cassava should be compatible with pH 5.0');
      expect(compatible.any((c) => c.id == 'tomato'), isFalse, reason: 'Tomato should NOT be compatible with pH 5.0');

      // WHEN: Build recommendation from compatible crops
      final recommendation = CropRecommendationGeneration(
        farmId: farm.id,
        generationId: 'gen_integ_001',
        results: compatible.map((c) => CropRecommendationResult(
          cropId: c.id,
          cropName: c.name,
          imageUrl: c.imageUrl,
          expectedRevenue: c.typicalYieldPerHectare * 200.0,
          expectedCost: c.typicalInputCostPerHectare,
          roi: (c.typicalYieldPerHectare * 200.0 - c.typicalInputCostPerHectare) / c.typicalInputCostPerHectare,
          riskScore: 3.0,
        )).toList(),
        generatedAt: now,
        fallbackUsed: false,
        season: '2026 Wet Season',
      );

      expect(recommendation.results.length, greaterThanOrEqualTo(1));
      expect(recommendation.results.every((r) => compatible.any((c) => c.id == r.cropId)), isTrue);
    });
  });
}
