// QYENOS — Profit Calculator Presentation: TransportCostEstimateCard
// Loop 232: Transportation cost estimator widget (Distance x Rate x Qty).

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';

class TransportCostEstimateCard extends StatelessWidget {
  const TransportCostEstimateCard({
    super.key,
    required this.distanceKm,
    required this.quantityKg,
    this.ratePerKmPerKg = 0.05, // Default 0.05 NGN/km/kg reference rate
  });

  final double distanceKm;
  final double quantityKg;
  final double ratePerKmPerKg;

  double get estimatedTransportCost => distanceKm * ratePerKmPerKg * quantityKg;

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
          const Icon(Icons.local_shipping, color: QyColors.primary700, size: 24),
          const SizedBox(width: QySpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Estimated Delivery / Transport Cost',
                  style: QyTextStyles.labelMedium.copyWith(color: QyColors.neutral800),
                ),
                Text(
                  '${distanceKm.toStringAsFixed(1)} km delivery distance',
                  style: QyTextStyles.bodySmall.copyWith(color: QyColors.neutral600),
                ),
              ],
            ),
          ),
          Text(
            '₦${estimatedTransportCost.round()}',
            style: QyTextStyles.titleMedium.copyWith(
              color: QyColors.primary900,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
