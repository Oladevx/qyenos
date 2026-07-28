// QYENOS — Home Presentation: NextActionsWidget
// Loop 238: Prioritized next-action cards synthesizing signals across weather, tasks, market demands, and profile.

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';

enum ActionPriority { high, medium, low }

class NextActionItem {
  const NextActionItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.priority,
    required this.icon,
    required this.onTap,
  });

  final String id;
  final String title;
  final String subtitle;
  final String actionLabel;
  final ActionPriority priority;
  final IconData icon;
  final VoidCallback onTap;
}

class NextActionsWidget extends StatelessWidget {
  const NextActionsWidget({
    super.key,
    required this.actions,
  });

  final List<NextActionItem> actions;

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) {
      // Loop 238 acceptance criteria: positive encouraging empty state
      return Container(
        padding: const EdgeInsets.all(QySpacing.lg),
        decoration: BoxDecoration(
          color: QyColors.successLight,
          borderRadius: QyRadius.mdAll,
          border: Border.all(color: QyColors.success.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: QyColors.success, size: 28),
            const SizedBox(width: QySpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("You're all caught up!", style: QyTextStyles.labelLarge),
                  Text(
                    'No urgent tasks or alerts requiring immediate action.',
                    style: QyTextStyles.bodySmall.copyWith(color: QyColors.neutral700),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Sort by priority (high → medium → low) and limit to top 3
    final sortedActions = List<NextActionItem>.from(actions)
      ..sort((a, b) => a.priority.index.compareTo(b.priority.index));
    final displayActions = sortedActions.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.bolt, color: QyColors.accentGold, size: 20),
            const SizedBox(width: QySpacing.xs),
            Text('Suggested Next Actions', style: QyTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: QySpacing.sm),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: displayActions.length,
          separatorBuilder: (_, __) => const SizedBox(height: QySpacing.xs),
          itemBuilder: (ctx, i) => _ActionCard(action: displayActions[i]),
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.action});

  final NextActionItem action;

  @override
  Widget build(BuildContext context) {
    Color borderClr = QyColors.neutral300;
    if (action.priority == ActionPriority.high) {
      borderClr = QyColors.error;
    } else if (action.priority == ActionPriority.medium) {
      borderClr = QyColors.warning;
    }

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: QyRadius.mdAll,
        side: BorderSide(color: borderClr.withOpacity(0.4)),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: borderClr.withOpacity(0.1),
          child: Icon(action.icon, color: borderClr, size: 20),
        ),
        title: Text(action.title, style: QyTextStyles.labelMedium),
        subtitle: Text(action.subtitle, style: QyTextStyles.bodySmall),
        trailing: TextButton(
          onPressed: action.onTap,
          child: Text(action.actionLabel, style: QyTextStyles.labelMedium.copyWith(color: QyColors.primary700)),
        ),
      ),
    );
  }
}
