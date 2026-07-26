// QYENOS — Weather Presentation Widgets: CurrentConditionsCard
// Loop 125: Current weather conditions card with temperature, humidity, wind, and offline staleness badge.

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/weather/domain/entities/weather_snapshot.dart';

class CurrentConditionsCard extends StatelessWidget {
  const CurrentConditionsCard({
    super.key,
    required this.snapshot,
  });

  final WeatherSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(QySpacing.xl),
      decoration: BoxDecoration(
        color: QyColors.primary900,
        borderRadius: QyRadius.lgAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                snapshot.currentCondition,
                style: QyTextStyles.titleMedium.copyWith(color: QyColors.primary200),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: snapshot.isStale ? QyColors.warning : QyColors.primary700,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  snapshot.isStale ? 'Cached Offline Data' : 'Live Snapshot',
                  style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: QySpacing.sm),
          Text(
            '${snapshot.currentTempC.toStringAsFixed(1)}°C',
            style: QyTextStyles.displaySmall.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: QySpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMetric('Humidity', '${snapshot.humidityPercent}%', Icons.water_drop_outlined),
              _buildMetric('Wind Speed', '${snapshot.windKph.toStringAsFixed(1)} km/h', Icons.air),
              _buildMetric('Updated', '${snapshot.fetchedAt.hour}:${snapshot.fetchedAt.minute.toString().padLeft(2, '0')}', Icons.access_time),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetric(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: QyColors.primary200, size: 18),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 10, color: QyColors.primary200)),
            Text(value, style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }
}
