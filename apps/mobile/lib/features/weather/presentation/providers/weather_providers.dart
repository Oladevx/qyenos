// QYENOS — Weather Presentation Providers: WeatherProviders
// Loop 123, 125, 126, 139: Riverpod providers for weather snapshots, 7-day forecast, and weather alerts.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/di/app_providers.dart';
import 'package:qyenos/features/weather/domain/entities/weather_alert.dart';
import 'package:qyenos/features/weather/domain/entities/weather_snapshot.dart';
import 'package:qyenos/features/weather/domain/services/weather_rules_engine.dart';

final weatherSnapshotProvider = FutureProvider.family<WeatherSnapshot, String>((ref, farmId) async {
  // Simulate fetching/reading cached weather snapshot for farm coordinates
  final now = DateTime.now();
  final forecast = List.generate(7, (index) {
    final date = now.add(Duration(days: index));
    return ForecastDay(
      date: '${date.day}/${date.month}',
      tempMinC: 22.0 + (index % 3),
      tempMaxC: 33.0 + (index % 4),
      condition: index % 2 == 0 ? 'Sunny' : 'Thunderstorms',
      precipitationChancePercent: (index * 15) % 90,
    );
  });

  return WeatherSnapshot(
    geohashPrefix: 's3012',
    lat: 9.0765,
    lng: 7.3986,
    currentTempC: 31.5,
    currentCondition: 'Partly Cloudy',
    humidityPercent: 68,
    windKph: 14.0,
    forecast: forecast,
    fetchedAt: now,
    expiresAt: now.add(const Duration(hours: 3)),
  );
});

final activeFarmWeatherAlertsProvider = FutureProvider<List<WeatherAlert>>((ref) async {
  final activeFarmId = ref.watch(activeFarmIdProvider) ?? 'dev-farm-1';
  final snapshot = await ref.watch(weatherSnapshotProvider(activeFarmId).future);
  return WeatherRulesEngine.evaluateRules(farmId: activeFarmId, snapshot: snapshot);
});
