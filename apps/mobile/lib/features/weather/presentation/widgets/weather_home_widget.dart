// QYENOS — Weather Presentation Widgets: WeatherHomeWidget
// Loop 139: Compact weather summary card for Home Dashboard integration.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/di/app_providers.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/weather/presentation/providers/weather_providers.dart';
import 'package:qyenos/features/weather/presentation/screens/weather_screen.dart';

class WeatherHomeWidget extends ConsumerWidget {
  const WeatherHomeWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeFarmId = ref.watch(activeFarmIdProvider) ?? 'dev-farm-1';
    final weatherAsync = ref.watch(weatherSnapshotProvider(activeFarmId));
    final alertsAsync = ref.watch(activeFarmWeatherAlertsProvider);

    return weatherAsync.when(
      data: (snapshot) {
        final alerts = alertsAsync.value ?? [];
        final hasAlert = alerts.isNotEmpty;

        return Card(
          color: hasAlert ? QyColors.warning.withAlpha(20) : QyColors.primary50,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: hasAlert ? QyColors.warning : QyColors.primary700,
              child: Icon(hasAlert ? Icons.warning_amber : Icons.wb_sunny, color: Colors.white),
            ),
            title: Text(
              '${snapshot.currentTempC.toStringAsFixed(1)}°C • ${snapshot.currentCondition}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              hasAlert ? '⚠️ ${alerts.first.message}' : 'Optimal field conditions today',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: hasAlert ? QyColors.error : QyColors.neutral600),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const WeatherScreen()),
              );
            },
          ),
        );
      },
      loading: () => const Card(child: ListTile(title: Text('Loading weather data...'))),
      error: (_, __) => const Card(child: ListTile(title: Text('Weather currently unavailable'))),
    );
  }
}
