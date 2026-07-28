// QYENOS — Profit Calculator Presentation: ComparisonToEstimateIndicator
// Loop 234: Visual indicator comparing custom scenario vs default platform reference estimate.

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';

class ComparisonToEstimateIndicator extends StatelessWidget {
  const ComparisonToEstimateIndicator({
    super.key,
    required this.customRoi,
    required this.defaultRoi,
    required this.customProfit,
    required this.defaultProfit,
  });

  final double customRoi;
  final double defaultRoi;
  final double customProfit;
  final double defaultProfit;

  @override
  Widget build(BuildContext context) {
    final roiDelta = customRoi - defaultRoi;
    final profitDelta = customProfit - defaultProfit;
    final isHigher = profitDelta >= 0;

    final color = isHigher ? QyColors.success : QyColors.warning;
    final icon = isHigher ? Icons.trending_up : Icons.trending_down;

    return Container(
      padding: const EdgeInsets.all(QySpacing.md),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: QyRadius.mdAll,
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: QySpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Scenario Comparison vs Platform Estimate',
                  style: QyTextStyles.labelLarge.copyWith(color: QyColors.neutral900),
                ),
                const SizedBox(height: 2),
                Text(
                  isHigher
                      ? 'Custom assumptions yield +${roiDelta.toStringAsFixed(1)}% higher ROI (+₦${profitDelta.round()} profit)'
                      : 'Custom assumptions yield ${roiDelta.toStringAsFixed(1)}% lower ROI (${profitDelta.round()} NGN profit)',
                  style: QyTextStyles.bodySmall.copyWith(color: QyColors.neutral700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
