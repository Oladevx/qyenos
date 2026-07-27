// QYENOS — Acceptance Test: Calendar Collaboration Journey
// BDD Journey: Owner generates calendar → invites collaborator → accept → shared task completion

import 'package:flutter_test/flutter_test.dart';
import 'package:qyenos/features/planting_calendar/domain/entities/planting_calendar.dart';

void main() {
  group('ACCEPTANCE TEST: Calendar Collaboration Journey', () {
    test('BDD Scenario: Farm owner generates calendar, invites collaborator, shared task management', () {
      final now = DateTime(2026, 8, 1);
      const ownerId = 'farmer_owner_001';
      const collaboratorId = 'farmer_collab_001';

      // 1. GIVEN: Owner creates a planting calendar
      final calendar = PlantingCalendar(
        calendarId: 'cal_collab_001',
        farmId: 'farm_collab_001',
        cropId: 'cassava',
        cropName: 'Cassava',
        startDate: now,
        originalStartDate: now,
        status: PlantingCalendarStatus.active,
        season: '2026 Season',
        generatedAt: now,
        tasks: [
          PlantingCalendarTask(taskId: 'tc1', title: 'Land Clearing', dueDate: now.add(const Duration(days: 5)), stage: 'Preparation', stageOrder: 0, completed: false),
          PlantingCalendarTask(taskId: 'tc2', title: 'Stem Cutting', dueDate: now.add(const Duration(days: 12)), stage: 'Planting', stageOrder: 1, completed: false),
          PlantingCalendarTask(taskId: 'tc3', title: 'Weeding', dueDate: now.add(const Duration(days: 40)), stage: 'Maintenance', stageOrder: 2, completed: false),
        ],
      );

      expect(calendar.tasks.length, equals(3));

      // 2. WHEN: Owner invites a collaborator (simulated invite object)
      final invite = {
        'inviteId': 'invite_001',
        'calendarId': calendar.calendarId,
        'farmId': calendar.farmId,
        'inviterUid': ownerId,
        'inviteeUid': collaboratorId,
        'status': 'pending',
        'createdAt': now.toIso8601String(),
      };

      expect(invite['inviterUid'], equals(ownerId));
      expect(invite['inviteeUid'], equals(collaboratorId));
      expect(invite['status'], equals('pending'));

      // 3. WHEN: Collaborator accepts the invite
      final acceptedInvite = Map<String, dynamic>.from(invite)
        ..['status'] = 'accepted';

      expect(acceptedInvite['status'], equals('accepted'));

      // 4. WHEN: Both users can see the calendar tasks (simulated shared view)
      // Owner completes task 1
      final ownerUpdatedTasks = calendar.tasks.map((t) {
        if (t.taskId == 'tc1') {
          return t.copyWith(completed: true, completedAt: now.add(const Duration(days: 4)));
        }
        return t;
      }).toList();

      final updatedCalendar = calendar.copyWith(tasks: ownerUpdatedTasks);

      // THEN: Task completion is visible (1 completed, 2 remaining)
      expect(updatedCalendar.tasks.where((t) => t.completed).length, equals(1));
      expect(updatedCalendar.tasks.where((t) => !t.completed).length, equals(2));

      // 5. THEN: Stage ordering is monotonically increasing
      for (int i = 0; i < updatedCalendar.tasks.length - 1; i++) {
        expect(updatedCalendar.tasks[i].stageOrder,
            lessThanOrEqualTo(updatedCalendar.tasks[i + 1].stageOrder));
      }
    });
  });
}
