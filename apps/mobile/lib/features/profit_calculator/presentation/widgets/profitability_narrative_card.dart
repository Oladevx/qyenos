// QYENOS — Profitability Agent Presentation: ProfitabilityNarrativeCard
// Loop 230: Card rendering the AI Profitability Agent's plain-language narrative explanation.

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';

class ProfitabilityNarrativeCard extends StatelessWidget {
  const ProfitabilityNarrativeCard({
    super.key,
    required this.narrative,
  });

  final String? narrative;

  @override
  Widget build(BuildContext context) {
    if (narrative == null || narrative!.trim().isEmpty) {
      return const SizedBox.shrink(); // Fallback: narrative-absent-on-failure
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: QySpacing.md),
      padding: const EdgeInsets.all(QySpacing.md),
      decoration: BoxDecoration(
        color: QyColors.primary50,
        borderRadius: QyRadius.mdAll,
        border: Border.all(color: QyColors.primary300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.psychology, color: QyColors.primary700, size: 20),
              const SizedBox(width: QySpacing.sm),
              Text(
                'AI Financial Analysis',
                style: QyTextStyles.labelLarge.copyWith(color: QyColors.primary900),
              ),
            ],
          ),
          const SizedBox(height: QySpacing.xs),
          Text(
            narrative!,
            style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral800),
          ),
        ],
      ),
    );
  }
}
