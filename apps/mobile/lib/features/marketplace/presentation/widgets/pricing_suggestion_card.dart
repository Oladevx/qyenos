// QYENOS — Marketplace Presentation: PricingSuggestionCard
// Loop 265: Reference pricing range suggestion widget for listing creation form.

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';

class PricingSuggestionCard extends StatelessWidget {
  const PricingSuggestionCard({
    super.key,
    required this.cropName,
    this.minPrice = 150.0,
    this.maxPrice = 220.0,
    this.hasSufficientData = true,
  });

  final String cropName;
  final double minPrice;
  final double maxPrice;
  final bool hasSufficientData;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(QySpacing.md),
      decoration: BoxDecoration(
        color: QyColors.neutral100,
        borderRadius: QyRadius.mdAll,
        border: Border.all(color: QyColors.neutral300),
      ),
      child: Row(
        children: [
          const Icon(Icons.analytics_outlined, color: QyColors.primary700, size: 22),
          const SizedBox(width: QySpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Suggested Price Range ($cropName)',
                  style: QyTextStyles.labelMedium.copyWith(color: QyColors.neutral900),
                ),
                const SizedBox(height: 2),
                Text(
                  hasSufficientData
                      ? '₦${minPrice.round()} – ₦${maxPrice.round()} / kg based on recent local market data.'
                      : 'Not enough local listing data yet — showing reference estimate.',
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
