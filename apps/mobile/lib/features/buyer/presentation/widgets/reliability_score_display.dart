// QYENOS — Buyer Presentation Widgets: ReliabilityScoreDisplay
// Loop 111: Buyer reliability score metric display with honest "New Buyer — No History Yet" empty state.

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/design_tokens.dart';

class ReliabilityScoreDisplay extends StatelessWidget {
  const ReliabilityScoreDisplay({
    super.key,
    required this.completedTransactions,
    this.reliabilityScore,
    this.averagePaymentTimeDays,
  });

  final int completedTransactions;
  final double? reliabilityScore;
  final double? averagePaymentTimeDays;

  @override
  Widget build(BuildContext context) {
    if (completedTransactions == 0 || reliabilityScore == null) {
      return Container(
        padding: const EdgeInsets.all(QySpacing.md),
        decoration: BoxDecoration(
          color: QyColors.primary50,
          borderRadius: QyRadius.mdAll,
          border: Border.all(color: QyColors.primary200),
        ),
        child: const Row(
          children: [
            Icon(Icons.new_releases_outlined, color: QyColors.primary700),
            SizedBox(width: QySpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'New Buyer — No History Yet',
                    style: TextStyle(fontWeight: FontWeight.bold, color: QyColors.primary900),
                  ),
                  Text(
                    'Reliability score will be computed automatically after completing first 3 transactions.',
                    style: TextStyle(fontSize: 12, color: QyColors.neutral600),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(QySpacing.md),
      decoration: BoxDecoration(
        color: QyColors.neutral100,
        borderRadius: QyRadius.mdAll,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Reliability Rating', style: TextStyle(fontSize: 12, color: QyColors.neutral600)),
              Text(
                '${reliabilityScore!.toStringAsFixed(1)} / 5.0 ⭐',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: QyColors.primary800),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('$completedTransactions Completed Deals', style: const TextStyle(fontSize: 12, color: QyColors.neutral700)),
              if (averagePaymentTimeDays != null)
                Text('Avg Payment: ${averagePaymentTimeDays!.toStringAsFixed(1)} days',
                    style: const TextStyle(fontSize: 12, color: QyColors.neutral600)),
            ],
          ),
        ],
      ),
    );
  }
}
