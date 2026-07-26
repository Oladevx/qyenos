// QYENOS — Soil Presentation Widgets: PhGauge
// Loop 134: pH level visual gauge meter showing acidity/alkalinity bands.

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/design_tokens.dart';

class PhGauge extends StatelessWidget {
  const PhGauge({
    super.key,
    required this.phValue,
  });

  final double phValue;

  @override
  Widget build(BuildContext context) {
    final isAcidic = phValue < 6.0;
    final isAlkaline = phValue > 7.5;
    final status = isAcidic
        ? 'Acidic'
        : isAlkaline
            ? 'Alkaline'
            : 'Slightly Acidic to Neutral (Optimal)';
    final color = (isAcidic || isAlkaline) ? QyColors.warning : QyColors.success;

    return Container(
      padding: const EdgeInsets.all(QySpacing.lg),
      decoration: BoxDecoration(
        color: QyColors.primary50,
        borderRadius: QyRadius.mdAll,
        border: Border.all(color: QyColors.primary200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Soil pH Level', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text(
                phValue.toStringAsFixed(1),
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: color),
              ),
            ],
          ),
          const SizedBox(height: QySpacing.xs),
          Text(status, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: QySpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: ((phValue - 3.0) / 7.0).clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: QyColors.neutral300,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: 4),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('3.0 (Acidic)', style: TextStyle(fontSize: 10, color: QyColors.neutral600)),
              Text('7.0 (Neutral)', style: TextStyle(fontSize: 10, color: QyColors.neutral600)),
              Text('10.0 (Alkaline)', style: TextStyle(fontSize: 10, color: QyColors.neutral600)),
            ],
          ),
        ],
      ),
    );
  }
}
