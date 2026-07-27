// QYENOS — StageTipsExpander Widget
// Loop 193: Expandable list of agricultural tips for a growth stage.
// Hides entirely when no tips available (clean fallback, no empty state shown).

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/design_tokens.dart';

class StageTipsExpander extends StatelessWidget {
  const StageTipsExpander({super.key, required this.tips});

  final List<String> tips;

  @override
  Widget build(BuildContext context) {
    if (tips.isEmpty) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: QyColors.accent700.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: QyColors.accent700.withValues(alpha: 0.2),
        ),
      ),
      child: ExpansionTile(
        leading: const Icon(
          Icons.lightbulb_outline_rounded,
          color: QyColors.accent700,
          size: 20,
        ),
        title: Text(
          'Tips for this stage',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: QyColors.accent700,
          ),
        ),
        iconColor: QyColors.accent700,
        collapsedIconColor: QyColors.accent700,
        children: tips
            .map(
              (tip) => Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.circle,
                      size: 6,
                      color: QyColors.accent700,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        tip,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF374151),
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
