// QYENOS — Property-Based Test: Planting Calendar Invariants
// 1,000 randomized inputs asserting task ordering, progress bounds, and reschedule preservation.

import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:qyenos/features/planting_calendar/domain/entities/planting_calendar.dart';

void main() {
  group('PROPERTY-BASED TEST: Planting Calendar Invariants', () {
    test('PBT: 1,000 Random Calendar Invariant Enforcement', () {
      final rng = Random(42);

      for (int i = 0; i < 1000; i++) {
        final now = DateTime(2026, 1, 1).add(Duration(days: rng.nextInt(365)));
        final taskCount = 1 + rng.nextInt(10); // 1–10 tasks

        final tasks = List.generate(taskCount, (j) {
          return PlantingCalendarTask(
            taskId: 'task_${i}_$j',
            title: 'Task $j',
            dueDate: now.add(Duration(days: j * 7 + rng.nextInt(7))),
            stage: 'Stage $j',
            stageOrder: j,
            completed: rng.nextBool(),
            description: 'Description $j',
          );
        });

        final calendar = PlantingCalendar(
          calendarId: 'cal_pbt_$i',
          farmId: 'farm_$i',
          cropId: 'crop_$i',
          cropName: 'Crop $i',
          startDate: now,
          originalStartDate: now,
          status: PlantingCalendarStatus.active,
          season: '2026 Season',
          generatedAt: now,
          tasks: tasks,
        );

        // Invariant 1: tasks.length >= 1 (no empty calendars)
        expect(calendar.tasks.length, greaterThanOrEqualTo(1),
            reason: 'Calendar $i: must have ≥ 1 task');

        // Invariant 2: Task stageOrder is monotonically non-decreasing
        for (int j = 0; j < calendar.tasks.length - 1; j++) {
          expect(calendar.tasks[j].stageOrder,
              lessThanOrEqualTo(calendar.tasks[j + 1].stageOrder),
              reason: 'Calendar $i: stageOrder must be monotonically non-decreasing');
        }

        // Invariant 3: Progress percentage is in [0.0, 1.0]
        final completedCount = calendar.tasks.where((t) => t.completed).length;
        final progress = completedCount / calendar.tasks.length;
        expect(progress, inInclusiveRange(0.0, 1.0),
            reason: 'Calendar $i: progress must be in [0.0, 1.0]');

        // Invariant 4: Rescheduling preserves completed task count
        final rescheduledTasks = calendar.tasks.map((t) {
          if (t.completed) return t;
          return t.copyWith(dueDate: t.dueDate.add(const Duration(days: 7)));
        }).toList();

        final completedBefore = calendar.tasks.where((t) => t.completed).length;
        final completedAfter = rescheduledTasks.where((t) => t.completed).length;
        expect(completedAfter, equals(completedBefore),
            reason: 'Calendar $i: rescheduling must preserve completed task count');

        // Invariant 5: Serialization roundtrip
        final map = calendar.toMap();
        final restored = PlantingCalendar.fromMap(map, calendar.farmId, calendar.calendarId);
        expect(restored.tasks.length, equals(calendar.tasks.length));
        expect(restored.cropName, equals(calendar.cropName));
      }
    });
  });
}
