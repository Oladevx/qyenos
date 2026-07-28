// QYENOS — Crop Recommendation Presentation: RoiIndicator Widget
// Loop 155 & 234: Dynamic indicator displaying crop ROI percentage with animated styling.

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';

class RoiIndicator extends StatelessWidget {
  const RoiIndicator({
    super.key,
    required this.roi,
  });

  final double roi;

  @override
  Widget build(BuildContext context) {
    final isPositive = roi >= 0;
    final color = isPositive ? QyColors.success : QyColors.error;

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
          Text('Projected ROI', style: QyTextStyles.bodySmall.copyWith(color: QyColors.neutral600)),
          const SizedBox(height: 2),
          Text(
            '${roi.toStringAsFixed(1)}%',
            style: QyTextStyles.titleMedium.copyWith(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
