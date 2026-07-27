// QYENOS — Task Detail Screen
// Loops 179, 180, 193: Full task info with stage badge, tips expander,
// and optimistic completion toggle.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/planting_calendar/domain/entities/planting_calendar.dart';
import 'package:qyenos/features/planting_calendar/presentation/providers/planting_calendar_providers.dart';
import 'package:qyenos/features/planting_calendar/presentation/widgets/stage_context_badge.dart';
import 'package:qyenos/features/planting_calendar/presentation/widgets/stage_tips_expander.dart';
import 'package:qyenos/features/planting_calendar/presentation/widgets/task_completion_checkbox.dart';

class TaskDetailScreen extends ConsumerStatefulWidget {
  const TaskDetailScreen({
    super.key,
    required this.farmId,
    required this.calendarId,
    required this.taskId,
    this.calendar,
  });

  final String farmId;
  final String calendarId;
  final String taskId;
  final PlantingCalendar? calendar;

  @override
  ConsumerState<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends ConsumerState<TaskDetailScreen> {
  bool? _localCompleted; // optimistic local state
  bool _isUpdating = false;

  PlantingCalendarTask? _findTask(PlantingCalendar cal) {
    try {
      return cal.tasks.firstWhere((t) => t.taskId == widget.taskId);
    } catch (_) {
      return null;
    }
  }

  Future<void> _toggleCompletion(PlantingCalendarTask task) async {
    final newVal = !(task.completed);
    setState(() {
      _localCompleted = newVal;
      _isUpdating = true;
    });

    final repo = ref.read(plantingCalendarRepositoryProvider);
    final result = await repo.updateTaskCompletion(
      widget.farmId,
      widget.calendarId,
      widget.taskId,
      newVal,
    );

    result.fold(
      (failure) {
        // Revert on failure
        setState(() {
          _localCompleted = task.completed;
          _isUpdating = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to update task. Try again.')),
          );
        }
      },
      (_) {
        setState(() => _isUpdating = false);
        ref.invalidate(activeCalendarsProvider(widget.farmId));
        if (kDebugMode) {
          debugPrint(
            '📊 Analytics: ${newVal ? 'planting_task_completed' : 'planting_task_uncompleted'}',
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (kDebugMode) {
      debugPrint('📊 Analytics: planting_task_detail_viewed');
    }

    // Use passed calendar if available; otherwise load from provider
    final asyncCalendar = widget.calendar != null
        ? AsyncData(widget.calendar)
        : ref.watch(
            calendarProvider(
              (farmId: widget.farmId, calendarId: widget.calendarId),
            ),
          );

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Task Details',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: Color(0xFF1A1A2E),
          ),
        ),
      ),
      body: asyncCalendar.when(
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (calendar) {
          if (calendar == null) {
            return const Center(child: Text('Calendar not found.'));
          }
          final task = _findTask(calendar);
          if (task == null) {
            return const Center(child: Text('Task not found.'));
          }

          final isCompleted = _localCompleted ?? task.completed;
          final status = isCompleted
              ? PlantingTaskStatus.completed
              : (task.dueDate.isBefore(DateTime.now())
                  ? PlantingTaskStatus.overdue
                  : PlantingTaskStatus.upcoming);

          final statusColor = switch (status) {
            PlantingTaskStatus.completed => QyColors.primary900,
            PlantingTaskStatus.overdue => const Color(0xFFDC2626),
            PlantingTaskStatus.upcoming => QyColors.accent700,
          };

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              task.title,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: isCompleted
                                    ? Colors.grey[400]
                                    : const Color(0xFF1A1A2E),
                                decoration: isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                          ),
                          if (_isUpdating)
                            const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          else
                            TaskCompletionCheckbox(
                              completed: isCompleted,
                              onToggle: (_) => _toggleCompletion(task),
                              color: statusColor,
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      StageContextBadge(stage: task.stage),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(
                            Icons.schedule_rounded,
                            size: 16,
                            color: statusColor,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Due: ${DateFormat('EEEE, MMMM d yyyy').format(task.dueDate)}',
                            style: TextStyle(
                              fontSize: 14,
                              color: statusColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Description
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'What to do',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF374151),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        // Fallback per Loop 179 spec: if description null → generic guidance
                        task.description ??
                            'Complete this step around '
                                '${DateFormat('MMMM d').format(task.dueDate)} '
                                'for best results.',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6B7280),
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Stage tips expander (hidden if empty — Loop 193)
                StageTipsExpander(tips: task.stageTips),
                const SizedBox(height: 32),
                // Mark complete / unmark button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          isCompleted ? Colors.grey[200] : QyColors.primary900,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: Icon(
                      isCompleted
                          ? Icons.undo_rounded
                          : Icons.check_circle_rounded,
                      color: isCompleted
                          ? const Color(0xFF6B7280)
                          : Colors.white,
                    ),
                    label: Text(
                      isCompleted ? 'Mark as incomplete' : 'Mark as done',
                      style: TextStyle(
                        color: isCompleted
                            ? const Color(0xFF6B7280)
                            : Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    onPressed:
                        _isUpdating ? null : () => _toggleCompletion(task),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
