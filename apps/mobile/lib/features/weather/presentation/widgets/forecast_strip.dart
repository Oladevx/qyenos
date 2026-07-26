// QYENOS — Weather Presentation Widgets: ForecastStrip
// Loop 125: Horizontal scrollable 7-day forecast strip and day tiles.

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/weather/domain/entities/weather_snapshot.dart';

class ForecastStrip extends StatelessWidget {
  const ForecastStrip({
    super.key,
    required this.forecast,
  });

  final List<ForecastDay> forecast;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: forecast.length,
        itemBuilder: (context, index) {
          final day = forecast[index];
          return Container(
            width: 90,
            margin: const EdgeInsets.only(right: QySpacing.sm),
            padding: const EdgeInsets.all(QySpacing.sm),
            decoration: BoxDecoration(
              color: QyColors.neutral100,
              borderRadius: QyRadius.mdAll,
              border: Border.all(color: QyColors.neutral300),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  day.date,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
                const SizedBox(height: 4),
                const Icon(Icons.wb_sunny_outlined, color: QyColors.warning, size: 24),
                const SizedBox(height: 4),
                Text(
                  '${day.tempMaxC.toInt()}° / ${day.tempMinC.toInt()}°',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${day.precipitationChancePercent}% rain',
                  style: const TextStyle(fontSize: 10, color: QyColors.neutral600),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
