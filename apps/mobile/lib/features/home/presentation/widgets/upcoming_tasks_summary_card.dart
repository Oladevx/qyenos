// QYENOS — Home Presentation: UpcomingTasksSummaryCard
// Loop 237: Summary card displaying active planting calendar tasks due soon.

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';

class UpcomingTasksSummaryCard extends StatelessWidget {
  const UpcomingTasksSummaryCard({
    super.key,
    required this.taskCount,
    required this.nextTaskTitle,
    required this.nextTaskDueDate,
    required this.onTap,
  });

  final int taskCount;
  final String? nextTaskTitle;
  final DateTime? nextTaskDueDate;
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
                backgroundColor: QyColors.primary100,
                child: Icon(Icons.calendar_today, color: QyColors.primary700, size: 20),
              ),
              const SizedBox(width: QySpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Active Planting Tasks', style: QyTextStyles.labelMedium),
                    Text(
                      nextTaskTitle != null
                          ? 'Next: $nextTaskTitle'
                          : '$taskCount tasks in current season',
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
