// QYENOS — Soil Presentation Widgets: FertilizerSuggestionCard
// Loop 135: Fertilizer recommendation card based on soil deficiencies with general guidance disclaimer.

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/soil/domain/services/fertilizer_rules_engine.dart';

class FertilizerSuggestionCard extends StatelessWidget {
  const FertilizerSuggestionCard({
    super.key,
    required this.recommendations,
  });

  final List<FertilizerRecommendation> recommendations;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(QySpacing.lg),
      decoration: BoxDecoration(
        color: QyColors.neutral100,
        borderRadius: QyRadius.mdAll,
        border: Border.all(color: QyColors.neutral300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.science_outlined, color: QyColors.primary700),
              SizedBox(width: QySpacing.sm),
              Text(
                'Fertilizer & Amendment Advice',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: QySpacing.sm),
          ...recommendations.map((rec) {
            return Padding(
              padding: const EdgeInsets.only(bottom: QySpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(rec.title, style: const TextStyle(fontWeight: FontWeight.bold, color: QyColors.primary900)),
                  Text(rec.description, style: const TextStyle(fontSize: 12, color: QyColors.neutral700)),
                  const SizedBox(height: 2),
                  Text('👉 ${rec.recommendedProduct}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: QyColors.primary800)),
                ],
              ),
            );
          }),
          const Divider(),
          const Text(
            '⚠️ Note: Suggestions provide general agronomic guidance based on your soil profile. Consult a regional extension officer for crop-specific dosage.',
            style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: QyColors.neutral600),
          ),
        ],
      ),
    );
  }
}
