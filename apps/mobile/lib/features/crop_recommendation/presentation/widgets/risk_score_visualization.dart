// QYENOS — Crop Recommendation Presentation: RiskScoreVisualization Widget
// Loop 168 & 234: Dynamic 1–10 risk score visualization widget with smooth transitions.

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';

class RiskScoreVisualization extends StatelessWidget {
  const RiskScoreVisualization({
    super.key,
    required this.riskScore,
  });

  final double riskScore;

  @override
  Widget build(BuildContext context) {
    Color color = QyColors.success;
    String label = 'Low Risk';
    if (riskScore > 6) {
      color = QyColors.error;
      label = 'High Risk';
    } else if (riskScore > 4) {
      color = QyColors.warning;
      label = 'Medium Risk';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: QySpacing.md, vertical: QySpacing.sm),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: QyRadius.mdAll,
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Risk Score ($label)', style: QyTextStyles.bodySmall.copyWith(color: QyColors.neutral600)),
          const SizedBox(height: 2),
          Text(
            '${riskScore.toStringAsFixed(1)} / 10',
            style: QyTextStyles.titleMedium.copyWith(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
