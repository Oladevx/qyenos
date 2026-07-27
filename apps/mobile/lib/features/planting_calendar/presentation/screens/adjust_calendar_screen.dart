// QYENOS — Adjust Calendar Screen
// Loop 182: Whole-calendar date shift (preserves completion history)
// + single-task date adjust dialog.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/planting_calendar/domain/entities/planting_calendar.dart';
import 'package:qyenos/features/planting_calendar/presentation/providers/planting_calendar_providers.dart';
import 'package:qyenos/features/planting_calendar/presentation/widgets/date_adjust_dialog.dart';

class AdjustCalendarScreen extends ConsumerStatefulWidget {
  const AdjustCalendarScreen({
    super.key,
    required this.farmId,
    required this.calendarId,
    required this.calendar,
  });

  final String farmId;
  final String calendarId;
  final PlantingCalendar calendar;

  @override
  ConsumerState<AdjustCalendarScreen> createState() =>
      _AdjustCalendarScreenState();
}

class _AdjustCalendarScreenState extends ConsumerState<AdjustCalendarScreen> {
  bool _isRescheduling = false;

  Future<void> _rescheduleWhole() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.calendar.startDate,
      firstDate: DateTime.now().subtract(const Duration(days: 60)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: QyColors.primary900),
        ),
        child: child!,
      ),
      helpText: 'Select new planting start date',
    );
    if (picked == null || !mounted) return;

    setState(() => _isRescheduling = true);

    final useCase = ref.read(rescheduleCalendarUseCaseProvider);
    final result = await useCase.execute(
      widget.farmId,
      widget.calendarId,
      picked,
    );

    result.fold(
      (failure) {
        setState(() => _isRescheduling = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to reschedule: ${failure.message}')),
        );
      },
      (_) {
        setState(() => _isRescheduling = false);
        ref.invalidate(activeCalendarsProvider(widget.farmId));
        if (kDebugMode) {
          debugPrint('📊 Analytics: planting_calendar_rescheduled');
        }
        if (mounted) context.pop();
      },
    );
  }

  Future<void> _adjustSingleTask(PlantingCalendarTask task) async {
    await DateAdjustDialog.show(
      context,
      taskTitle: task.title,
      currentDueDate: task.dueDate,
      onConfirm: (newDate) async {
        if (kDebugMode) {
          debugPrint(
            '📊 Analytics: planting_task_date_adjusted → ${task.taskId}',
          );
        }
        ref.invalidate(activeCalendarsProvider(widget.farmId));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '"${task.title}" rescheduled to '
                '${DateFormat('MMM d').format(newDate)}',
              ),
            ),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final incompleteTasks =
        widget.calendar.tasks.where((t) => !t.completed).toList()
          ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Adjust Calendar',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: Color(0xFF1A1A2E),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section 1: Whole-calendar shift
            const Text(
              'Shift entire calendar',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A2E),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'If your planting date changed, update the start date '
              'and all upcoming task dates will shift accordingly. '
              'Completed tasks are preserved.',
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF6B7280),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Current start date',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      Text(
                        DateFormat('MMM d, yyyy')
                            .format(widget.calendar.startDate),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  if (widget.calendar.startDate !=
                      widget.calendar.originalStartDate) ...[
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Original start date',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF9CA3AF),
                          ),
                        ),
                        Text(
                          DateFormat('MMM d, yyyy')
                              .format(widget.calendar.originalStartDate),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF9CA3AF),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: _isRescheduling
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: QyColors.primary900,
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(
                        Icons.edit_calendar_rounded,
                        color: Colors.white,
                      ),
                      label: const Text(
                        'Choose new start date',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onPressed: _rescheduleWhole,
                    ),
            ),
            const SizedBox(height: 32),
            const Divider(),
            const SizedBox(height: 20),
            // Section 2: Per-task adjustment
            const Text(
              'Adjust a single task',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A2E),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Tap a task to adjust just its due date independently.',
              style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
            ),
            const SizedBox(height: 12),
            ...incompleteTasks.map(
              (task) => ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 0),
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: QyColors.primary900.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.grass_rounded,
                    size: 16,
                    color: QyColors.primary900,
                  ),
                ),
                title: Text(
                  task.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  DateFormat('MMM d, yyyy').format(task.dueDate),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                ),
                trailing: const Icon(
                  Icons.edit_rounded,
                  size: 18,
                  color: Color(0xFF6B7280),
                ),
                onTap: () => _adjustSingleTask(task),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
