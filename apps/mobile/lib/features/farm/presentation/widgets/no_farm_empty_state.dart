// QYENOS — Farm Presentation Widgets: NoFarmEmptyState
// Loop 091 & 098: Reusable empty state card prompting farm creation.

import 'package:flutter/material.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/core/widgets/qy_button.dart';

class NoFarmEmptyState extends StatelessWidget {
  const NoFarmEmptyState({
    super.key,
    required this.onAddFarm,
  });

  final VoidCallback onAddFarm;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(QySpacing.xxl),
      decoration: BoxDecoration(
        color: QyColors.primary50,
        borderRadius: QyRadius.xlAll,
        border: Border.all(color: QyColors.primary200),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.agriculture_outlined, size: 64, color: QyColors.primary700),
          const SizedBox(height: QySpacing.lg),
          Text(
            'No Farm Added Yet',
            style: QyTextStyles.headlineSmall.copyWith(
              color: QyColors.primary900,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: QySpacing.xs),
          Text(
            'Add your farm location and crop profile to unlock AI recommendations, weather alerts, and buyer matches.',
            textAlign: TextAlign.center,
            style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral700),
          ),
          const SizedBox(height: QySpacing.xxl),
          QyButton(
            label: 'Add My First Farm',
            onPressed: onAddFarm,
          ),
        ],
      ),
    );
  }
}
