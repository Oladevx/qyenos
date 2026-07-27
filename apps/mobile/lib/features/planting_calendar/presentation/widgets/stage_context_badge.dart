// QYENOS — StageContextBadge Widget
// Loop 179: Chip displaying the growth stage label for a task.

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/design_tokens.dart';

class StageContextBadge extends StatelessWidget {
  const StageContextBadge({super.key, required this.stage});

  final String stage;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: QyColors.primary900.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: QyColors.primary900.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.eco_rounded,
            size: 14,
            color: QyColors.primary900,
          ),
          const SizedBox(width: 6),
          Text(
            stage,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: QyColors.primary900,
            ),
          ),
        ],
      ),
    );
  }
}
