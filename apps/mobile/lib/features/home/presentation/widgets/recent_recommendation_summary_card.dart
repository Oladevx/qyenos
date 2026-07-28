// QYENOS — Home Presentation: RecentRecommendationSummaryCard
// Loop 237: Summary card displaying top crop recommendation ROI and rationale.

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';

class RecentRecommendationSummaryCard extends StatelessWidget {
  const RecentRecommendationSummaryCard({
    super.key,
    required this.cropName,
    required this.roi,
    required this.rationale,
    required this.onTap,
  });

  final String cropName;
  final double roi;
  final String rationale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: QyRadius.mdAll,
        side: BorderSide(color: QyColors.neutral200),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: QyRadius.mdAll,
        child: Padding(
          padding: const EdgeInsets.all(QySpacing.md),
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: QyColors.accentGold,
                child: Icon(Icons.eco, color: Colors.white, size: 20),
              ),
              const SizedBox(width: QySpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Top Crop Recommendation: $cropName', style: QyTextStyles.labelMedium),
                    Text(
                      'Projected ROI: ${roi.toStringAsFixed(1)}% • $rationale',
                      style: QyTextStyles.bodySmall.copyWith(color: QyColors.neutral700),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: QyColors.neutral500),
            ],
          ),
        ),
      ),
    );
  }
}
