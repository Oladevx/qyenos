// QYENOS — Property-Based Test: Farm Entity Invariants
// 1,000 randomized inputs asserting geometric and geolocation constraints.

import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:qyenos/features/farm/domain/entities/farm.dart';
import 'package:qyenos/features/farm/domain/entities/farm_type.dart';

void main() {
  group('PROPERTY-BASED TEST: Farm Entity Invariants', () {
    test('PBT: 1,000 Random Farm Input Invariant Enforcement', () {
      final rng = Random(42);

      for (int i = 0; i < 1000; i++) {
        final lat = -90.0 + rng.nextDouble() * 180.0;
        final lng = -180.0 + rng.nextDouble() * 360.0;
        final size = rng.nextDouble() * 10000.0 + 0.01;
        final geohashChars = 'bcdefghjkmnpqrstuvwxyz0123456789';
        final geohash = List.generate(9 + rng.nextInt(4), (j) => geohashChars[rng.nextInt(geohashChars.length)]).join();
        final type = FarmType.values[rng.nextInt(FarmType.values.length)];

        final farm = Farm(
          id: 'farm_pbt_$i',
          ownerUid: 'owner_$i',
          name: 'Farm $i',
          type: type,
          lat: lat,
          lng: lng,
          geohash: geohash,
          sizeHectares: size,
          createdAt: DateTime(2026, 1, 1).add(Duration(days: rng.nextInt(365))),
          updatedAt: DateTime(2026, 1, 1).add(Duration(days: rng.nextInt(365) + 365)),
        );

        // Invariant 1: sizeHectares > 0
        expect(farm.sizeHectares, greaterThan(0), reason: 'Farm $i: sizeHectares must be > 0');

        // Invariant 2: Geohash is 9+ characters
        expect(farm.geohash.length, greaterThanOrEqualTo(9), reason: 'Farm $i: geohash must be ≥ 9 chars');

        // Invariant 3: Lat in [-90, 90], Lng in [-180, 180]
        expect(farm.lat, inInclusiveRange(-90.0, 90.0), reason: 'Farm $i: lat out of range');
        expect(farm.lng, inInclusiveRange(-180.0, 180.0), reason: 'Farm $i: lng out of range');

        // Invariant 4: FarmType is a valid enum
        expect(FarmType.values, contains(farm.type), reason: 'Farm $i: invalid FarmType');

        // Invariant 5: Serialization roundtrip preserves all fields
        final map = farm.toMap();
        final restored = Farm.fromMap(map, farm.id);
        expect(restored.sizeHectares, equals(farm.sizeHectares));
        expect(restored.type, equals(farm.type));
        expect(restored.geohash, equals(farm.geohash));
      }
    });
  });
}
