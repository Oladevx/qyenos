// QYENOS — Marketplace Presentation: FarmerReputationDisplay
// Loop 268: Aggregate rating and review count display for farmer reputation model.

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';

class FarmerReputationDisplay extends StatelessWidget {
  const FarmerReputationDisplay({
    super.key,
    this.rating = 4.8,
    this.reviewCount = 12,
  });

  final double rating;
  final int reviewCount;

  @override
  Widget build(BuildContext context) {
    if (reviewCount == 0) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: QyColors.neutral100,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          'New Seller',
          style: QyTextStyles.bodySmall.copyWith(color: QyColors.neutral700),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star, color: QyColors.accentGold, size: 16),
        const SizedBox(width: 2),
        Text(
          rating.toStringAsFixed(1),
          style: QyTextStyles.labelMedium.copyWith(fontWeight: FontWeight.bold),
        ),
        Text(
          ' ($reviewCount)',
          style: QyTextStyles.bodySmall.copyWith(color: QyColors.neutral600),
        ),
      ],
    );
  }
}
