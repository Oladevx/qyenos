// QYENOS — CalendarGridView Widget
// Loop 187: Monthly calendar grid using table_calendar package.
// Renders tasks as dot badges; multi-task days show count badge.

import 'package:flutter/material.dart';
import 'package:qyenos/features/planting_calendar/domain/entities/planting_calendar.dart';
import 'package:qyenos/features/planting_calendar/presentation/widgets/planting_task_tile.dart';
import 'package:table_calendar/table_calendar.dart';

class CalendarGridView extends StatefulWidget {
  const CalendarGridView({
    super.key,
    required this.tasks,
    required this.onTaskTap,
    required this.onTaskToggle,
  });

  final List<PlantingCalendarTask> tasks;
  final ValueChanged<PlantingCalendarTask> onTaskTap;
  final void Function(PlantingCalendarTask task, bool completed) onTaskToggle;

  @override
  State<CalendarGridView> createState() => _CalendarGridViewState();
}

class _CalendarGridViewState extends State<CalendarGridView> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  Map<DateTime, List<PlantingCalendarTask>> get _tasksByDay {
    final map = <DateTime, List<PlantingCalendarTask>>{};
    for (final task in widget.tasks) {
      final day = DateTime(
        task.dueDate.year,
        task.dueDate.month,
        task.dueDate.day,
      );
      map.putIfAbsent(day, () => []).add(task);
    }
    return map;
  }

  List<PlantingCalendarTask> _tasksForDay(DateTime day) {
    return _tasksByDay[DateTime(day.year, day.month, day.day)] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    final selectedTasks =
        _selectedDay != null ? _tasksForDay(_selectedDay!) : <PlantingCalendarTask>[];

    return Column(
      children: [
        TableCalendar<PlantingCalendarTask>(
          firstDay: DateTime.now().subtract(const Duration(days: 365)),
          lastDay: DateTime.now().add(const Duration(days: 730)),
          focusedDay: _focusedDay,
          selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
          eventLoader: _tasksForDay,
          calendarStyle: const CalendarStyle(
            todayDecoration: BoxDecoration(
              color: Color(0x261B5E20),
              shape: BoxShape.circle,
            ),
            selectedDecoration: BoxDecoration(
              color: Color(0xFF1B5E20),
              shape: BoxShape.circle,
            ),
            markerDecoration: BoxDecoration(
              color: Color(0xFFFF8F00),
              shape: BoxShape.circle,
            ),
            markersMaxCount: 3,
          ),
          headerStyle: const HeaderStyle(
            formatButtonVisible: false,
            titleCentered: true,
            titleTextStyle: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1B5E20),
            ),
          ),
          calendarBuilders: CalendarBuilders(
            markerBuilder: (context, day, events) {
              if (events.isEmpty) return const SizedBox.shrink();
              return Positioned(
                bottom: 4,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF8F00),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${events.length}',
                      style: const TextStyle(
                        fontSize: 9,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          onDaySelected: (selectedDay, focusedDay) {
            setState(() {
              _selectedDay = selectedDay;
              _focusedDay = focusedDay;
            });
          },
          onPageChanged: (focusedDay) {
            setState(() => _focusedDay = focusedDay);
          },
        ),
        if (_selectedDay != null && selectedTasks.isNotEmpty) ...[
          const Divider(height: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(top: 8, bottom: 24),
              children: selectedTasks
                  .map(
                    (task) => PlantingTaskTile(
                      task: task,
                      onTap: () => widget.onTaskTap(task),
                      onToggleComplete: (done) =>
                          widget.onTaskToggle(task, done),
                    ),
                  )
                  .toList(),
            ),
          ),
        ] else if (_selectedDay != null && selectedTasks.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'No tasks on this day.',
              style: TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }
}
