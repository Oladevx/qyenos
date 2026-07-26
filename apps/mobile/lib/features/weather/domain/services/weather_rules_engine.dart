// QYENOS — Weather Domain Services: WeatherRulesEngine
// Loop 127: Rules-based deterministic weather alert generator (drought, flood, heat stress fallback).

import 'package:qyenos/features/weather/domain/entities/weather_alert.dart';
import 'package:qyenos/features/weather/domain/entities/weather_snapshot.dart';

class WeatherRulesEngine {
  static List<WeatherAlert> evaluateRules({
    required String farmId,
    required WeatherSnapshot snapshot,
  }) {
    final alerts = <WeatherAlert>[];
    final now = DateTime.now();

    // 1. Flood Check: Single day forecast with precipitation >= 80%
    final floodDay = snapshot.forecast.any((d) => d.precipitationChancePercent >= 80);
    if (floodDay) {
      alerts.add(WeatherAlert(
        alertId: 'alert-flood-${now.millisecondsSinceEpoch}',
        farmId: farmId,
        alertType: WeatherAlertType.flood,
        severity: WeatherAlertSeverity.high,
        message: 'Heavy Rainfall & Flood Warning in your area.',
        recommendedAction: 'Ensure field drainage channels are clear and avoid applying liquid fertilizer.',
        triggeredAt: now,
        expiresAt: now.add(const Duration(days: 2)),
      ));
    }

    // 2. Drought Check: 5 or more days with precipitation <= 10%
    final dryDaysCount = snapshot.forecast.where((d) => d.precipitationChancePercent <= 10).length;
    if (dryDaysCount >= 5) {
      alerts.add(WeatherAlert(
        alertId: 'alert-drought-${now.millisecondsSinceEpoch}',
        farmId: farmId,
        alertType: WeatherAlertType.drought,
        severity: WeatherAlertSeverity.medium,
        message: 'Extended Dry Spell Detected ($dryDaysCount dry days forecast).',
        recommendedAction: 'Prepare drip irrigation or mulching to retain soil moisture.',
        triggeredAt: now,
        expiresAt: now.add(const Duration(days: 7)),
      ));
    }

    // 3. Heat Stress Check: Current temp >= 36°C or forecast max >= 38°C
    final heatDay = snapshot.forecast.any((d) => d.tempMaxC >= 38.0) || snapshot.currentTempC >= 36.0;
    if (heatDay) {
      alerts.add(WeatherAlert(
        alertId: 'alert-heat-${now.millisecondsSinceEpoch}',
        farmId: farmId,
        alertType: WeatherAlertType.heatStress,
        severity: WeatherAlertSeverity.high,
        message: 'Extreme Temperature & Heat Stress Warning.',
        recommendedAction: 'Provide shade cover for seedlings and irrigate during early morning or late evening.',
        triggeredAt: now,
        expiresAt: now.add(const Duration(days: 3)),
      ));
    }

    return alerts;
  }
}
