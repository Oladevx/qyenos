// QYENOS — Soil Presentation Widgets: NpkGauge
// Loop 134: NPK nutrient level visual gauge widget (low/healthy/high color coding).

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/design_tokens.dart';

class NpkGauge extends StatelessWidget {
  const NpkGauge({
    super.key,
    required this.label,
    required this.valuePpm,
    required this.idealMin,
    required this.idealMax,
  });

  final String label;
  final double valuePpm;
  final double idealMin;
  final double idealMax;

  @override
  Widget build(BuildContext context) {
    final isLow = valuePpm < idealMin;
    final isHigh = valuePpm > idealMax;
    final color = isLow
        ? QyColors.warning
        : isHigh
            ? QyColors.error
            : QyColors.success;
    final statusText = isLow
        ? 'Low'
        : isHigh
            ? 'High'
            : 'Optimal';

    return Container(
      padding: const EdgeInsets.all(QySpacing.md),
      decoration: BoxDecoration(
        color: QyColors.neutral100,
        borderRadius: QyRadius.mdAll,
        border: Border.all(color: QyColors.neutral300),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text('${valuePpm.toStringAsFixed(1)} ppm', style: const TextStyle(fontSize: 12, color: QyColors.neutral600)),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withAlpha(30),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: color),
            ),
            child: Text(
              statusText,
              style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
