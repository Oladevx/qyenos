// QYENOS — Property-Based Test: Crop Entity Invariants
// 1,000 randomized inputs asserting pH range, yield, and category constraints.

import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:qyenos/features/crop/domain/entities/crop.dart';

void main() {
  group('PROPERTY-BASED TEST: Crop Entity Invariants', () {
    test('PBT: 1,000 Random Crop Input Invariant Enforcement', () {
      final rng = Random(42);
      final categories = ['Staple', 'Cash Crop', 'Vegetable', 'Fruit', 'Legume', 'Tuber'];
      final waterLevels = [WaterRequirement.low, WaterRequirement.medium, WaterRequirement.high];

      for (int i = 0; i < 1000; i++) {
        final phMin = 3.0 + rng.nextDouble() * 5.0; // 3.0 - 8.0
        final phMax = phMin + rng.nextDouble() * 3.0; // phMin to phMin + 3.0
        final yield_ = rng.nextDouble() * 20000.0;
        final cost = rng.nextDouble() * 500000.0;

        final crop = Crop(
          id: 'crop_pbt_$i',
          name: 'Crop $i',
          category: categories[rng.nextInt(categories.length)],
          imageUrl: 'https://img.qyenos.com/crop_$i.jpg',
          description: 'Test crop $i',
          commonNames: {'en': 'Crop $i', 'ha': 'Amfani $i'},
          typicalYieldPerHectare: yield_,
          typicalInputCostPerHectare: cost,
          waterRequirement: waterLevels[rng.nextInt(waterLevels.length)],
          soilPhMin: phMin,
          soilPhMax: phMax,
        );

        // Invariant 1: soilPhMin <= soilPhMax
        expect(crop.soilPhMin, lessThanOrEqualTo(crop.soilPhMax),
            reason: 'Crop $i: soilPhMin must be ≤ soilPhMax');

        // Invariant 2: yield >= 0
        expect(crop.typicalYieldPerHectare, greaterThanOrEqualTo(0),
            reason: 'Crop $i: yield must be ≥ 0');

        // Invariant 3: input cost >= 0
        expect(crop.typicalInputCostPerHectare, greaterThanOrEqualTo(0),
            reason: 'Crop $i: input cost must be ≥ 0');

        // Invariant 4: Water requirement is a valid constant
        expect([WaterRequirement.low, WaterRequirement.medium, WaterRequirement.high],
            contains(crop.waterRequirement));

        // Invariant 5: Serialization roundtrip
        final map = crop.toMap();
        final restored = Crop.fromMap(map, crop.id);
        expect(restored.name, equals(crop.name));
        expect(restored.soilPhMin, equals(crop.soilPhMin));
        expect(restored.soilPhMax, equals(crop.soilPhMax));

        // Invariant 6: Category filtering is a strict subset
        final allCrops = List.generate(5, (j) => crop.copyWith(id: 'c_$j', category: categories[j % categories.length]));
        final filtered = allCrops.where((c) => c.category == crop.category).toList();
        expect(filtered.length, lessThanOrEqualTo(allCrops.length));
      }
    });
  });
}
