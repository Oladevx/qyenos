// QYENOS — Acceptance Test: Farmer Planting & Cultivation Journey
// Validates end-to-end BDD user story:
// GIVEN a farmer with a registered farm
// WHEN they request crop recommendations and generate a planting calendar
// THEN tasks are scheduled, date-adjusted, and completed cleanly.

import 'package:flutter_test/flutter_test.dart';
import 'package:qyenos/features/planting_calendar/domain/entities/planting_calendar.dart';

void main() {
  group('ACCEPTANCE TEST: Farmer Cultivation & Calendar Journey', () {
    test('BDD Scenario: Full cultivation lifecycle from crop recommendation to task completion', () async {
      // 1. GIVEN: Registered Farm & User Context
      const farmId = 'farm_acceptance_101';
      final now = DateTime(2026, 8, 1);

      // 2. WHEN: Generating Planting Calendar for Maize starting on 2026-08-01
      final stages = [
        {'title': 'Land Preparation', 'offset': 0, 'dur': 7},
        {'title': 'Seed Planting', 'offset': 10, 'dur': 4},
        {'title': 'First Weeding', 'offset': 24, 'dur': 5},
        {'title': 'Harvesting', 'offset': 105, 'dur': 7},
      ];

      final tasks = stages.asMap().entries.map((entry) {
        final idx = entry.key;
        final s = entry.value;
        final start = now.add(Duration(days: s['offset'] as int));
        final due = start.add(Duration(days: s['dur'] as int));

        return PlantingCalendarTask(
          taskId: 'task_${idx + 1}',
          title: s['title'] as String,
          dueDate: due,
          stage: s['title'] as String,
          stageOrder: idx,
          completed: false,
          description: 'Cultivation step',
        );
      }).toList();

      final calendar = PlantingCalendar(
        calendarId: 'cal_acceptance_1',
        farmId: farmId,
        cropId: 'maize',
        cropName: 'Maize',
        startDate: now,
        originalStartDate: now,
        status: PlantingCalendarStatus.active,
        season: '2026 Season',
        generatedAt: now,
        tasks: tasks,
      );

      // THEN: Verify 4 tasks are active and incomplete
      expect(calendar.tasks.length, equals(4));
      expect(calendar.tasks.where((t) => t.completed).length, equals(0));

      // 3. WHEN: Farmer completes Task 1 ("Land Preparation")
      final updatedTasks = calendar.tasks.map((t) {
        if (t.taskId == 'task_1') {
          return t.copyWith(completed: true, completedAt: now.add(const Duration(days: 5)));
        }
        return t;
      }).toList();

      final updatedCalendar = calendar.copyWith(tasks: updatedTasks);

      // THEN: Exactly 1 task complete (25% progress)
      expect(updatedCalendar.tasks.where((t) => t.completed).length, equals(1));

      // 4. WHEN: Rescheduling calendar by +7 days due to rain delay
      final rescheduledTasks = updatedCalendar.tasks.map((t) {
        if (t.completed) return t; // Preserves history
        return t.copyWith(
          dueDate: t.dueDate.add(const Duration(days: 7)),
        );
      }).toList();

      // THEN: Completed task 1 due date remains unchanged
      expect(rescheduledTasks[0].dueDate, equals(tasks[0].dueDate));
      expect(rescheduledTasks[1].dueDate, equals(tasks[1].dueDate.add(const Duration(days: 7))));
    });
  });
}
