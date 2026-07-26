// QYENOS — Buyer Presentation Widgets: PurchaseHistorySummaryCard
// Loop 112: Purchase history summary widget with honest "No Completed Purchases Yet" empty state.

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/design_tokens.dart';

class PurchaseHistorySummaryCard extends StatelessWidget {
  const PurchaseHistorySummaryCard({
    super.key,
    required this.completedPurchasesCount,
  });

  final int completedPurchasesCount;

  @override
  Widget build(BuildContext context) {
    if (completedPurchasesCount == 0) {
      return Container(
        padding: const EdgeInsets.all(QySpacing.lg),
        decoration: BoxDecoration(
          color: QyColors.neutral100,
          borderRadius: QyRadius.mdAll,
          border: Border.all(color: QyColors.neutral300),
        ),
        child: const Column(
          children: [
            Icon(Icons.history_outlined, size: 40, color: QyColors.neutral500),
            SizedBox(height: QySpacing.xs),
            Text(
              'No Completed Purchases Yet',
              style: TextStyle(fontWeight: FontWeight.bold, color: QyColors.neutral800),
            ),
            SizedBox(height: 4),
            Text(
              'Once you fulfill demand requests or contract farming agreements, your purchase history summary will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: QyColors.neutral600),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(QySpacing.lg),
      decoration: BoxDecoration(
        color: QyColors.primary50,
        borderRadius: QyRadius.mdAll,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Row(
            children: [
              Icon(Icons.receipt_long, color: QyColors.primary700),
              SizedBox(width: QySpacing.sm),
              Text(
                'Completed Purchases',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          Text(
            '$completedPurchasesCount Orders',
            style: const TextStyle(fontWeight: FontWeight.bold, color: QyColors.primary900),
          ),
        ],
      ),
    );
  }
}
