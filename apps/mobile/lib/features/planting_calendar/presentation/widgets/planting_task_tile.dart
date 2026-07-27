// QYENOS — PlantingTaskTile Widget
// Loop 178: Compact timeline tile showing task status with color coding.

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/planting_calendar/domain/entities/planting_calendar.dart';
import 'package:qyenos/features/planting_calendar/presentation/widgets/task_completion_checkbox.dart';

class PlantingTaskTile extends StatelessWidget {
  const PlantingTaskTile({
    super.key,
    required this.task,
    required this.onTap,
    required this.onToggleComplete,
  });

  final PlantingCalendarTask task;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggleComplete;

  Color _statusColor(PlantingTaskStatus status) {
    return switch (status) {
      PlantingTaskStatus.completed => QyColors.primary900,
      PlantingTaskStatus.overdue => const Color(0xFFDC2626),
      PlantingTaskStatus.upcoming => QyColors.accent700,
    };
  }

  IconData _statusIcon(PlantingTaskStatus status) {
    return switch (status) {
      PlantingTaskStatus.completed => Icons.check_circle_rounded,
      PlantingTaskStatus.overdue => Icons.warning_amber_rounded,
      PlantingTaskStatus.upcoming => Icons.schedule_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final status = task.status;
    final color = _statusColor(status);
    final isDone = status == PlantingTaskStatus.completed;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withValues(alpha: 0.3),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              TaskCompletionCheckbox(
                completed: isDone,
                onToggle: onToggleComplete,
                color: color,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDone
                            ? Colors.grey[400]
                            : const Color(0xFF1A1A2E),
                        decoration:
                            isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          _statusIcon(status),
                          size: 12,
                          color: color,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          DateFormat('MMM d, yyyy').format(task.dueDate),
                          style: TextStyle(
                            fontSize: 12,
                            color: color,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            task.stage,
                            style: TextStyle(
                              fontSize: 10,
                              color: color,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: Colors.grey[300],
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
