// QYENOS — Weather Presentation Widgets: WeatherAlertBanner
// Loop 126: Prominent weather alert warning banner with severity color-coding and AI reasoning.

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/weather/domain/entities/weather_alert.dart';

class WeatherAlertBanner extends StatelessWidget {
  const WeatherAlertBanner({
    super.key,
    required this.alert,
  });

  final WeatherAlert alert;

  @override
  Widget build(BuildContext context) {
    final isHigh = alert.severity == WeatherAlertSeverity.high;
    final bg = isHigh ? QyColors.error.withAlpha(20) : QyColors.warning.withAlpha(30);
    final border = isHigh ? QyColors.error : QyColors.warning;

    return Container(
      margin: const EdgeInsets.only(bottom: QySpacing.md),
      padding: const EdgeInsets.all(QySpacing.md),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: QyRadius.mdAll,
        border: Border.all(color: border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isHigh ? Icons.warning_amber : Icons.info_outline,
                color: border,
              ),
              const SizedBox(width: QySpacing.sm),
              Expanded(
                child: Text(
                  '${alert.alertType.displayName} • ${alert.severity.displayName}',
                  style: TextStyle(fontWeight: FontWeight.bold, color: border),
                ),
              ),
              if (alert.aiEnhanced)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: QyColors.primary700,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text('AI Enhanced', style: TextStyle(color: Colors.white, fontSize: 10)),
                ),
            ],
          ),
          const SizedBox(height: QySpacing.xs),
          Text(alert.message, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(alert.recommendedAction, style: const TextStyle(fontSize: 12, color: QyColors.neutral700)),
          if (alert.reasoningSummary != null) ...[
            const SizedBox(height: QySpacing.xs),
            Text(alert.reasoningSummary!, style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: QyColors.neutral600)),
          ],
        ],
      ),
    );
  }
}
