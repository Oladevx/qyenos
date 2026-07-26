// QYENOS — Farmer Onboarding Test Suite
// Loop 100: Consolidated unit & widget test suite for Phase 3 (Loops 076-100).

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/features/farm/data/utils/geohash_util.dart';
import 'package:qyenos/features/farm/domain/entities/farm.dart';
import 'package:qyenos/features/farm/domain/entities/farm_draft.dart';
import 'package:qyenos/features/farm/domain/entities/farm_type.dart';
import 'package:qyenos/features/farm/presentation/providers/farm_providers.dart';

void main() {
  group('GeohashUtil', () {
    test('encodes known lat/lng coordinates accurately', () {
      final geohash = GeohashUtil.encode(12.0022, 8.5920, precision: 7);
      expect(geohash.length, equals(7));
      expect(geohash, startsWith('s4'));
    });

    test('distanceKm calculates correct geodesic distance between Kano and Kaduna', () {
      // Kano: 12.0022° N, 8.5920° E; Kaduna: 10.5105° N, 7.4165° E (~210km)
      final dist = GeohashUtil.distanceKm(12.0022, 8.5920, 10.5105, 7.4165);
      expect(dist, greaterThan(180.0));
      expect(dist, lessThan(250.0));
    });
  });

  group('Farm & FarmDraft Entities', () {
    test('FarmDraft defaults and serialization round-trip', () {
      const draft = FarmDraft(
        name: 'Kano Estate',
        type: FarmType.commercial,
        sizeHectares: 10.5,
      );

      final map = draft.toMap();
      final rehydrated = FarmDraft.fromMap(map);

      expect(rehydrated.name, equals('Kano Estate'));
      expect(rehydrated.type, equals(FarmType.commercial));
      expect(rehydrated.sizeHectares, equals(10.5));
    });

    test('Farm model fromMap and toMap round-trip', () {
      final now = DateTime.now();
      final farm = Farm(
        id: 'f1',
        ownerUid: 'u1',
        name: 'Green Field',
        type: FarmType.greenhouse,
        lat: 12.0,
        lng: 8.5,
        geohash: 's07t0q1',
        sizeHectares: 5.0,
        createdAt: now,
      );

      final map = farm.toMap();
      final rehydrated = Farm.fromMap(map, 'f1');

      expect(rehydrated.name, equals('Green Field'));
      expect(rehydrated.type, equals(FarmType.greenhouse));
      expect(rehydrated.geohash, equals('s07t0q1'));
    });
  });

  group('Farm Presentation Notifiers', () {
    test('FarmDraftNotifier updates step fields', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(farmDraftProvider.notifier);
      notifier.updateNameAndType('Kaduna Maize', FarmType.commercial);

      final draft = container.read(farmDraftProvider);
      expect(draft.name, equals('Kaduna Maize'));
      expect(draft.type, equals(FarmType.commercial));
    });

    test('FarmsListNotifier manages farm CRUD', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(farmsListProvider.notifier);
      const newFarm = Farm(
        id: 'f2',
        ownerUid: 'u1',
        name: 'New Farm',
        type: FarmType.smallholder,
        lat: 12.1,
        lng: 8.6,
        geohash: 's07t0q2',
        sizeHectares: 3.0,
      );

      await notifier.addFarm(newFarm);
      var farms = container.read(farmsListProvider).value ?? [];
      expect(farms.length, equals(2));

      await notifier.deleteFarm('f2');
      farms = container.read(farmsListProvider).value ?? [];
      expect(farms.length, equals(1));
    });
  });
}
