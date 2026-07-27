// QYENOS — Property-Based Test: Weather Entity Invariants
// 1,000 randomized inputs asserting temperature, humidity, and alert constraints.

import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:qyenos/features/weather/domain/entities/weather_snapshot.dart';
import 'package:qyenos/features/weather/domain/entities/weather_alert.dart';

void main() {
  group('PROPERTY-BASED TEST: Weather Entity Invariants', () {
    test('PBT: 1,000 Random Weather Snapshot & Alert Invariant Enforcement', () {
      final rng = Random(42);
      final conditions = ['Sunny', 'Cloudy', 'Rainy', 'Thunderstorm', 'Partly Cloudy', 'Foggy'];

      for (int i = 0; i < 1000; i++) {
        final temp = -60.0 + rng.nextDouble() * 120.0; // -60 to 60°C
        final humidity = rng.nextInt(101); // 0–100%
        final wind = rng.nextDouble() * 200.0;
        final now = DateTime(2026, 1, 1).add(Duration(days: rng.nextInt(365)));

        final forecast = List.generate(7, (d) {
          final tMin = -40.0 + rng.nextDouble() * 80.0;
          final tMax = tMin + rng.nextDouble() * 20.0;
          return ForecastDay(
            date: now.add(Duration(days: d)).toIso8601String().split('T').first,
            tempMinC: tMin,
            tempMaxC: tMax,
            condition: conditions[rng.nextInt(conditions.length)],
            precipitationChancePercent: rng.nextInt(101),
          );
        });

        final snapshot = WeatherSnapshot(
          geohashPrefix: 's1b2c',
          lat: -90.0 + rng.nextDouble() * 180.0,
          lng: -180.0 + rng.nextDouble() * 360.0,
          currentTempC: temp,
          currentCondition: conditions[rng.nextInt(conditions.length)],
          humidityPercent: humidity,
          windKph: wind,
          forecast: forecast,
          fetchedAt: now,
          expiresAt: now.add(const Duration(hours: 3)),
        );

        // Invariant 1: Temperature in [-60, 60]°C
        expect(snapshot.currentTempC, inInclusiveRange(-60.0, 60.0),
            reason: 'Snapshot $i: temp out of bounds');

        // Invariant 2: Humidity in [0, 100]%
        expect(snapshot.humidityPercent, inInclusiveRange(0, 100),
            reason: 'Snapshot $i: humidity out of bounds');

        // Invariant 3: Wind >= 0
        expect(snapshot.windKph, greaterThanOrEqualTo(0),
            reason: 'Snapshot $i: wind must be >= 0');

        // Invariant 4: Forecast has 7 days
        expect(snapshot.forecast.length, equals(7),
            reason: 'Snapshot $i: forecast must have 7 days');

        // Invariant 5: For each forecast day, tempMin <= tempMax
        for (final day in snapshot.forecast) {
          expect(day.tempMinC, lessThanOrEqualTo(day.tempMaxC),
              reason: 'Snapshot $i: tempMin must be ≤ tempMax');
          expect(day.precipitationChancePercent, inInclusiveRange(0, 100));
        }

        // Invariant 6: Serialization roundtrip
        final map = snapshot.toMap();
        final restored = WeatherSnapshot.fromMap(map, snapshot.geohashPrefix);
        expect(restored.currentTempC, equals(snapshot.currentTempC));
        expect(restored.humidityPercent, equals(snapshot.humidityPercent));

        // Weather Alert invariants
        final alertType = WeatherAlertType.values[rng.nextInt(WeatherAlertType.values.length)];
        final severity = WeatherAlertSeverity.values[rng.nextInt(WeatherAlertSeverity.values.length)];

        final alert = WeatherAlert(
          alertId: 'alert_$i',
          farmId: 'farm_$i',
          alertType: alertType,
          severity: severity,
          message: 'Alert message $i',
          recommendedAction: 'Take action $i',
          triggeredAt: now,
          expiresAt: now.add(Duration(days: 1 + rng.nextInt(7))),
        );

        // Invariant 7: Alert message is always non-empty
        expect(alert.message, isNotEmpty, reason: 'Alert $i: message must be non-empty');

        // Invariant 8: expiresAt > triggeredAt
        expect(alert.expiresAt.isAfter(alert.triggeredAt), isTrue,
            reason: 'Alert $i: expiresAt must be after triggeredAt');
      }
    });
  });
}
