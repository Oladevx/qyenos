// QYENOS — Weather Presentation Screens: WeatherScreen
// Loop 125: Main Weather & 7-Day Forecast screen with active alerts.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/di/app_providers.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/weather/presentation/providers/weather_providers.dart';
import 'package:qyenos/features/weather/presentation/widgets/current_conditions_card.dart';
import 'package:qyenos/features/weather/presentation/widgets/forecast_strip.dart';
import 'package:qyenos/features/weather/presentation/widgets/weather_alert_banner.dart';

class WeatherScreen extends ConsumerWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeFarmId = ref.watch(activeFarmIdProvider) ?? 'dev-farm-1';
    final weatherAsync = ref.watch(weatherSnapshotProvider(activeFarmId));
    final alertsAsync = ref.watch(activeFarmWeatherAlertsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Regional Weather & Forecast'),
      ),
      body: SafeArea(
        child: weatherAsync.when(
          data: (snapshot) {
            final alerts = alertsAsync.value ?? [];

            return SingleChildScrollView(
              padding: const EdgeInsets.all(QySpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CurrentConditionsCard(snapshot: snapshot),
                  const SizedBox(height: QySpacing.xl),

                  if (alerts.isNotEmpty) ...[
                    Text(
                      'Active Weather Warnings',
                      style: QyTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold, color: QyColors.error),
                    ),
                    const SizedBox(height: QySpacing.sm),
                    ...alerts.map((a) => WeatherAlertBanner(alert: a)),
                    const SizedBox(height: QySpacing.lg),
                  ],

                  Text(
                    '7-Day Agro Forecast',
                    style: QyTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: QySpacing.sm),
                  ForecastStrip(forecast: snapshot.forecast),
                ],
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(
            child: Text('Error loading weather data: $err'),
          ),
        ),
      ),
    );
  }
}
