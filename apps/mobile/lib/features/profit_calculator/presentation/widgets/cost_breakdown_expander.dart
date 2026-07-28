// QYENOS — Profit Calculator Presentation: CostBreakdownExpander
// Loop 231: Expandable widget showing itemized seed, fertilizer, and labor costs.

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/profit_calculator/domain/entities/cost_breakdown.dart';

class CostBreakdownExpander extends StatefulWidget {
  const CostBreakdownExpander({
    super.key,
    required this.breakdown,
    required this.farmSizeHectares,
  });

  final CostBreakdown? breakdown;
  final double farmSizeHectares;

  @override
  State<CostBreakdownExpander> createState() => _CostBreakdownExpanderState();
}

class _CostBreakdownExpanderState extends State<CostBreakdownExpander> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    if (widget.breakdown == null) {
      return const SizedBox.shrink(); // Graceful fallback per Loop 231 acceptance criteria
    }

    final bd = widget.breakdown!;
    final hectares = widget.farmSizeHectares;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: QyRadius.mdAll,
        side: BorderSide(color: QyColors.neutral300),
      ),
      elevation: 0,
      child: Column(
        children: [
          ListTile(
            title: Text('Itemized Cost Breakdown', style: QyTextStyles.labelLarge),
            subtitle: Text('Sourced from ${bd.source}', style: QyTextStyles.bodySmall),
            trailing: IconButton(
              icon: Icon(_isExpanded ? Icons.expand_less : Icons.expand_more),
              onPressed: () => setState(() => _isExpanded = !_isExpanded),
            ),
            onTap: () => setState(() => _isExpanded = !_isExpanded),
          ),
          if (_isExpanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(QySpacing.md),
              child: Column(
                children: [
                  _row('Seed / Planting Materials', bd.seedCostPerHectare * hectares),
                  _row('Fertilizer & Soil Inputs', bd.fertilizerCostPerHectare * hectares),
                  _row('Labor & Field Operations', bd.laborCostPerHectare * hectares),
                  if (bd.otherCostPerHectare > 0)
                    _row('Other Inputs', bd.otherCostPerHectare * hectares),
                  const Divider(),
                  _row('Total Itemized Cost', bd.totalItemizedCost * hectares, isTotal: true),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(String label, double amount, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: QySpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: isTotal
                ? QyTextStyles.labelLarge.copyWith(fontWeight: FontWeight.bold)
                : QyTextStyles.bodySmall,
          ),
          Text(
            '₦${amount.round()}',
            style: isTotal
                ? QyTextStyles.labelLarge.copyWith(color: QyColors.primary700, fontWeight: FontWeight.bold)
                : QyTextStyles.bodyMedium,
          ),
        ],
      ),
    );
  }
}
