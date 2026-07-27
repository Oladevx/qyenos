// QYENOS — Crop Comparison Screen: Side-by-Side Crop Comparison
// Loop 167: Side-by-side comparison of 2–3 crops selected by the farmer.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/core/widgets/qy_card.dart';
import 'package:qyenos/features/crop_recommendation/domain/entities/crop_recommendation_generation.dart';

class CropComparisonScreen extends StatelessWidget {
  const CropComparisonScreen({super.key, required this.crops});

  final List<CropRecommendationResult> crops;

  @override
  Widget build(BuildContext context) {
    if (kDebugMode) {
      debugPrint(
        '📊 Analytics: crop_comparison_viewed cropIds=${crops.map((c) => c.cropId).toList()}',
      );
    }

    final List<_CropMetricRow> rows = [
      _CropMetricRow(
        label: 'Expected ROI',
        values: crops.map((c) => '+${c.roi.toStringAsFixed(1)}%').toList(),
      ),
      _CropMetricRow(
        label: 'Input Cost',
        values: crops.map((c) => '₦${c.expectedCost.toStringAsFixed(0)}').toList(),
      ),
      _CropMetricRow(
        label: 'Expected Revenue',
        values: crops.map((c) => '₦${c.expectedRevenue.toStringAsFixed(0)}').toList(),
      ),
      _CropMetricRow(
        label: 'Net Profit',
        values: crops
            .map(
              (c) =>
                  '₦${(c.expectedRevenue - c.expectedCost).toStringAsFixed(0)}',
            )
            .toList(),
      ),
      _CropMetricRow(
        label: 'Risk Score (1-10)',
        values: crops.map((c) => c.riskScore.toStringAsFixed(1)).toList(),
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Compare Crops')),
      body: Padding(
        padding: const EdgeInsets.all(QySpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Crop Name Headers
            Row(
              children: [
                const Expanded(flex: 2, child: SizedBox()),
                ...crops.map(
                  (c) => Expanded(
                    flex: 2,
                    child: Center(
                      child: Text(
                        c.cropName,
                        style: QyTextStyles.titleMedium,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const Divider(),

            // Metric Rows
            ...rows.map(_buildMetricRow),

            const SizedBox(height: QySpacing.lg),

            // Recommendation nudge
            if (crops.isNotEmpty)
              QyCard(
                child: Row(
                  children: [
                    const Icon(Icons.emoji_events, color: QyColors.primary900),
                    const SizedBox(width: QySpacing.sm),
                    Expanded(
                      child: Text(
                        '🌟 ${crops.reduce((a, b) => a.roi > b.roi ? a : b).cropName} has the highest projected ROI.',
                        style: QyTextStyles.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricRow(_CropMetricRow row) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(row.label, style: QyTextStyles.labelLarge),
          ),
          ...row.values.map(
            (v) => Expanded(
              flex: 2,
              child: Center(
                child: Text(v, style: QyTextStyles.bodyMedium),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CropMetricRow {
  const _CropMetricRow({required this.label, required this.values});

  final String label;
  final List<String> values;
}
