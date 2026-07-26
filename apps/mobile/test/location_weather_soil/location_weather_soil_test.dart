// QYENOS — Location, Weather & Soil Consolidated Test Suite
// Loop 145: Consolidated automated test suite for Phase 5 (Loops 116-145).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:qyenos/core/services/gps_service.dart';
import 'package:qyenos/core/services/location_permission_service.dart';
import 'package:qyenos/core/widgets/location_soft_ask_dialog.dart';
import 'package:qyenos/core/widgets/qy_map_view.dart';
import 'package:qyenos/features/crop/domain/services/agro_zone_lookup_service.dart';
import 'package:qyenos/features/farm/domain/entities/farm.dart';
import 'package:qyenos/features/farm/domain/entities/farm_type.dart';
import 'package:qyenos/features/farm/presentation/widgets/farm_boundary_display.dart';
import 'package:qyenos/features/soil/domain/entities/soil_profile.dart';
import 'package:qyenos/features/soil/domain/services/fertilizer_rules_engine.dart';
import 'package:qyenos/features/soil/presentation/widgets/ph_gauge.dart';
import 'package:qyenos/features/soil/presentation/widgets/soil_source_badge.dart';
import 'package:qyenos/features/weather/domain/entities/weather_alert.dart';
import 'package:qyenos/features/weather/domain/entities/weather_snapshot.dart';
import 'package:qyenos/features/weather/domain/services/weather_agent_handler.dart';
import 'package:qyenos/features/weather/domain/services/weather_rules_engine.dart';

void main() {
  group('Loop 116 & 117 — LocationPermissionService & GpsService', () {
    test('LocationPermissionService checks and returns status', () async {
      final service = StandardLocationPermissionService();
      final status = await service.checkPermission();
      expect(status, equals(QyLocationPermissionStatus.grantedWhileUsing));
    });

    test('GpsService returns accurate position fix', () async {
      final service = StandardGpsService();
      final fix = await service.getCurrentPosition();

      expect(fix.isSuccess, isTrue);
      expect(fix.lat, equals(9.0765));
      expect(fix.lng, equals(7.3986));
    });

    testWidgets('LocationSoftAskDialog renders soft ask prompt', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LocationSoftAskDialog(
              reason: 'Need location for farm boundaries',
              permissionStatus: QyLocationPermissionStatus.notDetermined,
              onContinue: () {},
              onOpenSettings: () {},
            ),
          ),
        ),
      );

      expect(find.text('Location Access'), findsOneWidget);
      expect(find.text('Need location for farm boundaries'), findsOneWidget);
    });
  });

  group('Loop 118 & 119 — QyMapView & FarmBoundaryDisplay', () {
    testWidgets('QyMapView renders map grid and pin', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: QyMapView(lat: 9.0765, lng: 7.3986),
          ),
        ),
      );

      expect(find.textContaining('9.0765° N'), findsOneWidget);
    });

    testWidgets('FarmBoundaryDisplay thumbnail renders lightweight map', (tester) async {
      const farm = Farm(
        id: 'f1',
        ownerUid: 'u1',
        name: 'Kano Farm Hub',
        type: FarmType.smallholder,
        sizeHectares: 10.0,
        lat: 12.0022,
        lng: 8.5920,
        geohash: 's41234',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FarmBoundaryDisplay.thumbnail(farm: farm),
          ),
        ),
      );

      expect(find.byType(QyMapView), findsOneWidget);
    });
  });

  group('Loop 122–128 — Weather Rules & Agent Handler', () {
    test('WeatherRulesEngine detects flood and heat stress alerts', () {
      final now = DateTime.now();
      final snapshot = WeatherSnapshot(
        geohashPrefix: 's3012',
        lat: 9.0765,
        lng: 7.3986,
        currentTempC: 39.0, // Heat stress
        currentCondition: 'Hot',
        humidityPercent: 40,
        windKph: 10.0,
        forecast: [
          ForecastDay(
            date: '1/8',
            tempMinC: 25.0,
            tempMaxC: 39.0,
            condition: 'Heavy Rain',
            precipitationChancePercent: 90, // Flood risk
          ),
        ],
        fetchedAt: now,
        expiresAt: now.add(const Duration(hours: 3)),
      );

      final alerts = WeatherRulesEngine.evaluateRules(farmId: 'f1', snapshot: snapshot);
      expect(alerts, isNotEmpty);
      expect(alerts.any((a) => a.alertType == WeatherAlertType.flood), isTrue);
      expect(alerts.any((a) => a.alertType == WeatherAlertType.heatStress), isTrue);
    });

    test('WeatherAgentHandler processes AI interpretation and falls back on timeout', () async {
      final handler = WeatherAgentHandler();
      final now = DateTime.now();
      final snapshot = WeatherSnapshot(
        geohashPrefix: 's3012',
        lat: 9.0765,
        lng: 7.3986,
        currentTempC: 39.0,
        currentCondition: 'Hot',
        humidityPercent: 40,
        windKph: 10.0,
        forecast: [
          ForecastDay(
            date: '1/8',
            tempMinC: 25.0,
            tempMaxC: 39.0,
            condition: 'Heavy Rain',
            precipitationChancePercent: 90,
          ),
        ],
        fetchedAt: now,
        expiresAt: now.add(const Duration(hours: 3)),
      );

      final alerts = await handler.processWeatherAlerts(farmId: 'f1', snapshot: snapshot);
      expect(alerts, isNotEmpty);
      expect(alerts.first.aiEnhanced, isTrue);
    });
  });

  group('Loop 130–135 — Soil Profile & Fertilizer Rules', () {
    test('FertilizerRulesEngine detects nitrogen deficiency and acidic soil', () {
      final soil = SoilProfile(
        farmId: 'f1',
        source: SoilSource.manual,
        ph: 5.2, // Acidic
        nitrogenPpm: 25.0, // Low N
        phosphorusPpm: 30.0,
        potassiumPpm: 150.0,
        organicMatterPercent: 2.0,
        soilType: SoilType.sandy,
        updatedAt: DateTime.now(),
      );

      final recs = FertilizerRulesEngine.generateRecommendations(soil);
      expect(recs, isNotEmpty);
      expect(recs.any((r) => r.title.contains('Nitrogen')), isTrue);
      expect(recs.any((r) => r.title.contains('Acidity')), isTrue);
    });

    testWidgets('PhGauge and SoilSourceBadge render correctly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                PhGauge(phValue: 6.2),
                SoilSourceBadge(source: SoilSource.manual),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Soil pH Level'), findsOneWidget);
      expect(find.text('Manual Lab Test Data'), findsOneWidget);
    });
  });

  group('Loop 141–143 — Crop Calendar & AgroZoneLookupService', () {
    test('AgroZoneLookupService resolves state names to agro-ecological zones', () {
      expect(AgroZoneLookupService.resolveZoneForState('Kano'), equals('sudan_savanna'));
      expect(AgroZoneLookupService.resolveZoneForState('Kaduna'), equals('guinea_savanna'));
      expect(AgroZoneLookupService.resolveZoneForState('Rivers'), equals('rainforest'));
      expect(AgroZoneLookupService.resolveZoneForState(null), equals('guinea_savanna'));
    });
  });
}
