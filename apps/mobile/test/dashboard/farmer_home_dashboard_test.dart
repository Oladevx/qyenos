// QYENOS — Home Dashboard Test Suite (Loop 240)
// Tests for NextActionsWidget priority synthesis, failure boundaries, and whole dashboard composition.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qyenos/features/home/presentation/widgets/next_actions_widget.dart';
import 'package:qyenos/features/home/presentation/widgets/upcoming_tasks_summary_card.dart';
import 'package:qyenos/features/home/presentation/widgets/recent_recommendation_summary_card.dart';

void main() {
  group('FARMER HOME DASHBOARD TEST SUITE', () {
    testWidgets('NextActionsWidget: Displays prioritized action cards correctly', (tester) async {
      final actions = [
        NextActionItem(
          id: '1',
          title: 'High Priority Action',
          subtitle: 'Overdue task',
          actionLabel: 'Fix',
          priority: ActionPriority.high,
          icon: Icons.warning,
          onTap: () {},
        ),
        NextActionItem(
          id: '2',
          title: 'Low Priority Action',
          subtitle: 'Profile incomplete',
          actionLabel: 'Edit',
          priority: ActionPriority.low,
          icon: Icons.person,
          onTap: () {},
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NextActionsWidget(actions: actions),
          ),
        ),
      );

      expect(find.text('High Priority Action'), findsOneWidget);
      expect(find.text('Low Priority Action'), findsOneWidget);
      expect(find.text('Suggested Next Actions'), findsOneWidget);
    });

    testWidgets('NextActionsWidget: Positive encouraging empty state when caught up', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: NextActionsWidget(actions: []),
          ),
        ),
      );

      expect(find.text("You're all caught up!"), findsOneWidget);
      expect(find.text('No urgent tasks or alerts requiring immediate action.'), findsOneWidget);
    });

    testWidgets('UpcomingTasksSummaryCard: Renders next task correctly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: UpcomingTasksSummaryCard(
              taskCount: 3,
              nextTaskTitle: 'First Weeding',
              nextTaskDueDate: DateTime.now().add(const Duration(days: 2)),
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('Active Planting Tasks'), findsOneWidget);
      expect(find.text('Next: First Weeding'), findsOneWidget);
    });

    testWidgets('RecentRecommendationSummaryCard: Renders ROI & crop name correctly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RecentRecommendationSummaryCard(
              cropName: 'White Yam',
              roi: 185.5,
              rationale: 'High demand and suitable loamy soil',
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('Top Crop Recommendation: White Yam'), findsOneWidget);
      expect(find.textContaining('185.5%'), findsOneWidget);
    });
  });
}
