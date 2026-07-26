// QYENOS — Farmer Onboarding Test Suite
// Loop 100: Consolidated unit & widget test suite for Phase 3 (Loops 076-100).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:qyenos/features/farm/data/utils/farm_csv_exporter.dart';
import 'package:qyenos/features/farm/data/utils/geohash_util.dart';
import 'package:qyenos/features/farm/domain/entities/farm.dart';
import 'package:qyenos/features/farm/domain/entities/farm_draft.dart';
import 'package:qyenos/features/farm/domain/entities/farm_type.dart';
import 'package:qyenos/features/farm/presentation/providers/farm_providers.dart';
import 'package:qyenos/features/farm/presentation/screens/admin_farm_search_screen.dart';
import 'package:qyenos/features/farm/presentation/widgets/no_farm_empty_state.dart';

void main() {
  group('Loop 095 — GeohashUtil & Proximity Query', () {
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

    test('getNeighbors produces 8 surrounding geohash cells', () {
      final center = GeohashUtil.encode(12.0022, 8.5920, precision: 3);
      final neighbors = GeohashUtil.getNeighbors(center);
      expect(neighbors.length, equals(8));
      expect(neighbors.toSet().length, equals(8)); // All 8 distinct
    });

    test('queryProximity includes boundary points within radius and excludes distant points', () {
      const kanoCenterLat = 12.0022;
      const kanoCenterLng = 8.5920;

      final testFarms = [
        // ~5km away
        Farm(
          id: 'f1',
          ownerUid: 'u1',
          name: 'Close Farm',
          type: FarmType.smallholder,
          lat: 12.0400,
          lng: 8.5920,
          geohash: GeohashUtil.encode(12.0400, 8.5920, precision: 7),
          sizeHectares: 2.0,
        ),
        // ~210km away (Kaduna)
        Farm(
          id: 'f2',
          ownerUid: 'u2',
          name: 'Distant Farm',
          type: FarmType.commercial,
          lat: 10.5105,
          lng: 7.4165,
          geohash: GeohashUtil.encode(10.5105, 7.4165, precision: 7),
          sizeHectares: 50.0,
        ),
      ];

      final results = GeohashUtil.queryProximity(
        farms: testFarms,
        centerLat: kanoCenterLat,
        centerLng: kanoCenterLng,
        radiusKm: 20.0,
      );

      expect(results.length, equals(1));
      expect(results.first.name, equals('Close Farm'));
    });
  });

  group('Loop 097 — FarmCsvExporter', () {
    test('generates valid CSV and handles RFC-4180 special character escaping', () {
      final farms = [
        Farm(
          id: 'f1',
          ownerUid: 'u1',
          name: 'Standard Farm',
          type: FarmType.smallholder,
          lat: 12.0,
          lng: 8.5,
          geohash: 's412345',
          sizeHectares: 5.0,
          countryCode: 'NG',
        ),
        Farm(
          id: 'f2',
          ownerUid: 'u2',
          name: 'Complex "Green" Farm, LLC',
          type: FarmType.commercial,
          lat: 10.5,
          lng: 7.4,
          geohash: 's398765',
          sizeHectares: 25.5,
          countryCode: 'NG',
        ),
      ];

      final csv = FarmCsvExporter.generateCsv(farms);
      expect(csv, contains('ID,Name,Type,Latitude,Longitude,SizeHectares,Geohash,CountryCode'));
      expect(csv, contains('Standard Farm'));
      // Escaped quotes & comma in name
      expect(csv, contains('"Complex ""Green"" Farm, LLC"'));
    });
  });

  group('Loop 076–090 — Farm & FarmDraft Entities and Presentation State', () {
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

  group('Loop 096 — AdminFarmSearchScreen Widget Test', () {
    testWidgets('renders Admin Farm Directory search bar and filter chips', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: AdminFarmSearchScreen(),
          ),
        ),
      );

      expect(find.text('Admin Farm Directory'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('All Types'), findsOneWidget);
    });
  });

  group('Loop 098 — NoFarmEmptyState Widget Test', () {
    testWidgets('renders empty state card when zero farms exist', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: NoFarmEmptyState(onAddFarm: () {}),
            ),
          ),
        ),
      );

      expect(find.text('No Farm Added Yet'), findsOneWidget);
      expect(find.text('Add My First Farm'), findsOneWidget);
    });
  });
}
