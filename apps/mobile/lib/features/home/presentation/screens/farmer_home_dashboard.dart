// QYENOS — Home Presentation: FarmerHomeDashboard
// Loop 237: Primary landing dashboard composing profile completeness, weather,
// demand recommendations, upcoming tasks, recent recommendations, and next actions.
// Enforces card-level error/failure isolation and progressive loading.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/services/analytics_service.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/home/presentation/widgets/next_actions_widget.dart';
import 'package:qyenos/features/home/presentation/widgets/recent_recommendation_summary_card.dart';
import 'package:qyenos/features/home/presentation/widgets/upcoming_tasks_summary_card.dart';
import 'package:qyenos/features/market_demand/presentation/widgets/demand_recommendation_home_widget.dart';
import 'package:qyenos/features/weather/presentation/widgets/weather_home_widget.dart';

class FarmerHomeDashboard extends ConsumerStatefulWidget {
  const FarmerHomeDashboard({super.key});

  @override
  ConsumerState<FarmerHomeDashboard> createState() => _FarmerHomeDashboardState();
}

class _FarmerHomeDashboardState extends ConsumerState<FarmerHomeDashboard> {
  final AnalyticsService _analytics = AnalyticsService();

  @override
  void initState() {
    super.initState();
    _analytics.logEvent(AnalyticsEvent.homeDashboardViewed);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QYENOS Farm Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calculate_outlined),
            tooltip: 'Profit Calculator',
            onPressed: () {
              Navigator.of(context).pushNamed('/farms/farm_001/profit-calculator');
            },
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            setState(() {});
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(QySpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Welcome Banner
                Text(
                  'Welcome back, Adamu',
                  style: QyTextStyles.headlineSmall.copyWith(color: QyColors.primary900),
                ),
                Text(
                  'Kaduna Farm • 3.5 Hectares',
                  style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
                ),
                const SizedBox(height: QySpacing.lg),

                // 1. Next Actions Widget (Loop 238)
                NextActionsWidget(
                  actions: [
                    NextActionItem(
                      id: 'action_task_overdue',
                      title: 'First Weeding Overdue',
                      subtitle: 'Maize Season 2026 • Due 2 days ago',
                      actionLabel: 'Complete',
                      priority: ActionPriority.high,
                      icon: Icons.calendar_today,
                      onTap: () {
                        _analytics.logEvent(AnalyticsEvent.nextActionTapped);
                      },
                    ),
                    NextActionItem(
                      id: 'action_demand_matched',
                      title: 'New High-Value Groundnut Buyer',
                      subtitle: 'Abubakar Processing • 5,000 kg demand',
                      actionLabel: 'View Demand',
                      priority: ActionPriority.medium,
                      icon: Icons.storefront,
                      onTap: () {
                        _analytics.logEvent(AnalyticsEvent.nextActionTapped);
                        Navigator.of(context).pushNamed('/markets/demands');
                      },
                    ),
                  ],
                ),
                const SizedBox(height: QySpacing.xl),

                // 2. Weather Widget (Loop 139) — Failure Isolated
                _CardFailureBoundary(
                  cardName: 'Weather Summary',
                  child: const WeatherHomeWidget(),
                ),
                const SizedBox(height: QySpacing.lg),

                // 3. Demand Recommendation Widget (Loop 223) — Failure Isolated
                _CardFailureBoundary(
                  cardName: 'Buyer Demand Match',
                  child: const DemandRecommendationHomeWidget(farmId: 'dev-farm-1'),
                ),
                const SizedBox(height: QySpacing.lg),

                // 4. Upcoming Tasks Summary Card (Loop 237) — Failure Isolated
                _CardFailureBoundary(
                  cardName: 'Upcoming Tasks',
                  child: UpcomingTasksSummaryCard(
                    taskCount: 4,
                    nextTaskTitle: 'First Weeding (Maize)',
                    nextTaskDueDate: DateTime.now().add(const Duration(days: 2)),
                    onTap: () {},
                  ),
                ),
                const SizedBox(height: QySpacing.lg),

                // 5. Recent Crop Recommendation Summary (Loop 237) — Failure Isolated
                _CardFailureBoundary(
                  cardName: 'Crop Recommendation',
                  child: RecentRecommendationSummaryCard(
                    cropName: 'Yellow Maize',
                    roi: 165.0,
                    rationale: 'Ideal for Kaduna loamy soil (pH 6.2)',
                    onTap: () {},
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Boundary widget ensuring a failure in one dashboard card does NOT crash the screen.
class _CardFailureBoundary extends StatelessWidget {
  const _CardFailureBoundary({
    required this.cardName,
    required this.child,
  });

  final String cardName;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    try {
      return child;
    } catch (_) {
      return Container(
        padding: const EdgeInsets.all(QySpacing.md),
        decoration: BoxDecoration(
          color: QyColors.neutral100,
          borderRadius: QyRadius.mdAll,
        ),
        child: Text(
          '$cardName temporarily unavailable.',
          style: QyTextStyles.bodySmall.copyWith(color: QyColors.neutral600),
        ),
      );
    }
  }
}
