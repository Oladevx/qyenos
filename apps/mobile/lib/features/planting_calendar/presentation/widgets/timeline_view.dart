// QYENOS — TimelineView Widget
// Loop 178: Chronological list of PlantingTaskTiles sorted by dueDate.

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:qyenos/features/planting_calendar/domain/entities/planting_calendar.dart';
import 'package:qyenos/features/planting_calendar/presentation/widgets/planting_task_tile.dart';

class TimelineView extends StatelessWidget {
  const TimelineView({
    super.key,
    required this.tasks,
    required this.onTaskTap,
    required this.onTaskToggle,
  });

  final List<PlantingCalendarTask> tasks;
  final ValueChanged<PlantingCalendarTask> onTaskTap;
  final void Function(PlantingCalendarTask task, bool completed) onTaskToggle;

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return const Center(
        child: Text(
          'No tasks in this calendar.',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    final sorted = [...tasks]
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

    // Group by month for section headers
    final grouped = <String, List<PlantingCalendarTask>>{};
    for (final task in sorted) {
      final key = DateFormat('MMMM yyyy').format(task.dueDate);
      grouped.putIfAbsent(key, () => []).add(task);
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: grouped.entries.expand((entry) {
        return [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
            child: Text(
              entry.key,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF6B7280),
                letterSpacing: 0.5,
              ),
            ),
          ),
          ...entry.value.map(
            (task) => PlantingTaskTile(
              task: task,
              onTap: () => onTaskTap(task),
              onToggleComplete: (done) => onTaskToggle(task, done),
            ),
          ),
        ];
      }).toList(),
    );
  }
}
