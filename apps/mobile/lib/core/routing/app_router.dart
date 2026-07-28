// QYENOS — Core Routing: GoRouter Configuration
// Central router with shell route (bottom nav), auth guard, and role guard.
// All route names are constants — never use raw strings.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:qyenos/core/di/app_providers.dart';
import 'package:qyenos/core/routing/route_guards.dart';
import 'package:qyenos/features/auth/presentation/screens/account_recovery_screen.dart';
import 'package:qyenos/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:qyenos/features/auth/presentation/screens/phone_auth_screen.dart';
import 'package:qyenos/features/auth/presentation/screens/role_selection_screen.dart';
import 'package:qyenos/features/buyer/presentation/screens/buyer_dashboard_screen.dart';
import 'package:qyenos/features/buyer/presentation/screens/buyer_onboarding_stepper_screen.dart';
import 'package:qyenos/features/crop_recommendation/domain/entities/crop_recommendation_generation.dart';
import 'package:qyenos/features/crop_recommendation/presentation/screens/crop_comparison_screen.dart';
import 'package:qyenos/features/crop_recommendation/presentation/screens/crop_recommendation_detail_screen.dart';
import 'package:qyenos/features/crop_recommendation/presentation/screens/crop_recommendation_screen.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/farm/presentation/screens/admin_farm_search_screen.dart';
import 'package:qyenos/features/farm/presentation/screens/farmer_onboarding_stepper_screen.dart';
import 'package:qyenos/features/auth/domain/models/user_role.dart';
import 'package:qyenos/features/home/presentation/screens/farmer_home_dashboard.dart';
import 'package:qyenos/features/home/presentation/screens/farmer_home_screen.dart';
import 'package:qyenos/features/profit_calculator/presentation/screens/profit_calculator_screen.dart';
import 'package:qyenos/features/profit_calculator/presentation/screens/saved_scenarios_list_screen.dart';
import 'package:qyenos/features/planting_calendar/domain/entities/planting_calendar.dart';
import 'package:qyenos/features/planting_calendar/presentation/screens/adjust_calendar_screen.dart';
import 'package:qyenos/features/planting_calendar/presentation/screens/crop_start_date_picker_screen.dart';
import 'package:qyenos/features/planting_calendar/presentation/screens/planting_calendar_screen.dart';
import 'package:qyenos/features/planting_calendar/presentation/screens/task_detail_screen.dart';
import 'package:qyenos/features/market_demand/domain/entities/buyer_demand.dart';
import 'package:qyenos/features/market_demand/presentation/screens/buyer_demand_list_screen.dart';
import 'package:qyenos/features/market_demand/presentation/screens/demand_creation_screen.dart';
import 'package:qyenos/features/market_demand/presentation/screens/demand_detail_screen.dart';
import 'package:qyenos/features/market_demand/presentation/screens/my_reservations_screen.dart';
import 'package:qyenos/features/messaging/presentation/screens/message_thread_screen.dart';
import 'package:qyenos/features/profile/presentation/screens/public_profile_screen.dart';
import 'package:qyenos/features/profile/presentation/screens/settings_screen.dart';
import 'package:qyenos/features/marketplace/presentation/screens/marketplace_browse_screen.dart';
import 'package:qyenos/features/marketplace/presentation/screens/listing_creation_screen.dart';
import 'package:qyenos/features/marketplace/presentation/screens/my_listings_screen.dart';
import 'package:qyenos/features/marketplace/presentation/screens/saved_listings_screen.dart';
import 'package:qyenos/features/contract_farming/presentation/screens/contract_creation_screen.dart';
import 'package:qyenos/features/contract_farming/presentation/screens/my_contracts_screen.dart';
import 'package:qyenos/features/home/presentation/screens/role_dashboards/admin_dashboard_screen.dart';
import 'package:qyenos/features/home/presentation/screens/role_dashboards/equipment_owner_dashboard_screen.dart';
import 'package:qyenos/features/home/presentation/screens/role_dashboards/financier_dashboard_screen.dart';
import 'package:qyenos/features/home/presentation/screens/role_dashboards/government_dashboard_screen.dart';
import 'package:qyenos/features/home/presentation/screens/role_dashboards/logistics_dashboard_screen.dart';
import 'package:qyenos/features/home/presentation/screens/role_dashboards/processor_dashboard_screen.dart';
import 'package:qyenos/features/home/presentation/screens/role_dashboards/storage_operator_dashboard_screen.dart';

// ── Route Constants ───────────────────────────────────────────

abstract final class QyRoutes {
  // Auth
  static const String splash = '/';
  static const String auth = '/auth';
  static const String phoneEntry = '/auth/phone';
  static const String otpVerify = '/auth/otp';
  static const String googleSignIn = '/auth/google';
  static const String roleSelection = '/auth/role';

  // Onboarding
  static const String onboarding = '/onboarding';
  static const String farmCreate = '/onboarding/farm';
  static const String buyerCreate = '/onboarding/buyer';
  static const String buyerDashboard = '/buyer/dashboard';

  // Main shell
  static const String home = '/home';
  static const String markets = '/markets';
  static const String aiAdvisor = '/ai';
  static const String calendar = '/calendar';
  static const String profile = '/profile';

  // Features
  static const String weatherDetail = '/weather';
  static const String cropRecommendation = '/crop-recommendation';
  static const String cropRecommendationDetail = '/crop-recommendation/:cropId';
  static const String cropComparison = '/crop-recommendation/compare';
  static const String cropRecommendationResult = '/crop-recommendation/result';
  static const String buyerMatches = '/markets/matches';
  static const String demandDetail = '/markets/demands/:demandId';
  static const String notifications = '/notifications';
  static const String settings = '/settings';

  // Planting Calendar
  static const String plantingCalendar = '/farms/:farmId/calendar';
  static const String newCalendar = '/farms/:farmId/calendar/new';
  static const String taskDetail = '/farms/:farmId/calendar/:calendarId/task/:taskId';
  static const String adjustCalendar = '/farms/:farmId/calendar/:calendarId/adjust';
}

// ── Router Provider ───────────────────────────────────────────

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: QyRoutes.splash,
    refreshListenable: RouterNotifier(ref),
    redirect: (context, state) => routeGuard(state, authState),
    routes: [
      // ── Splash ─────────────────────────────────────────────
      GoRoute(
        path: QyRoutes.splash,
        builder: (context, state) => const _SplashPlaceholder(),
      ),

      // ── Auth ───────────────────────────────────────────────
      GoRoute(
        path: QyRoutes.auth,
        builder: (context, state) => const PhoneAuthScreen(),
        routes: [
          GoRoute(
            path: 'phone',
            builder: (context, state) => const PhoneAuthScreen(),
          ),
          GoRoute(
            path: 'otp',
            builder: (context, state) => const PhoneAuthScreen(),
          ),
          GoRoute(
            path: 'google',
            builder: (context, state) =>
                const _PlaceholderScreen(title: 'Google Sign In'),
          ),
          GoRoute(
            path: 'role',
            builder: (context, state) => const RoleSelectionScreen(),
          ),
          GoRoute(
            path: 'forgot-password',
            builder: (context, state) => const ForgotPasswordScreen(),
          ),
          GoRoute(
            path: 'recovery',
            builder: (context, state) => const AccountRecoveryScreen(),
          ),
        ],
      ),

      // ── Onboarding ─────────────────────────────────────────
      GoRoute(
        path: QyRoutes.onboarding,
        builder: (context, state) => const RoleSelectionScreen(),
        routes: [
          GoRoute(
            path: 'farm',
            builder: (context, state) => Consumer(
              builder: (context, ref, child) {
                return FarmerOnboardingStepperScreen(
                  onCompleted: () {
                    ref.read(onboardingCompletedProvider.notifier).completeOnboarding();
                    context.go(QyRoutes.home);
                  },
                );
              },
            ),
          ),
          GoRoute(
            path: 'buyer',
            builder: (context, state) => Consumer(
              builder: (context, ref, child) {
                return BuyerOnboardingStepperScreen(
                  onCompleted: () {
                    ref.read(onboardingCompletedProvider.notifier).completeOnboarding();
                    context.go(QyRoutes.buyerDashboard);
                  },
                );
              },
            ),
          ),
        ],
      ),

      GoRoute(
        path: QyRoutes.buyerDashboard,
        builder: (context, state) => const BuyerDashboardScreen(),
      ),

      // ── Contract Farming Routes (Batch 13 — Loops 271–290) ────
      GoRoute(
        path: '/contracts/my-contracts',
        builder: (context, state) => const MyContractsScreen(),
      ),
      GoRoute(
        path: '/contracts/create',
        builder: (context, state) => ContractCreationScreen(
          farmId: state.uri.queryParameters['farmId'] ?? 'farm_001',
          targetFarmerUid: state.uri.queryParameters['farmerUid'],
          targetBuyerUid: state.uri.queryParameters['buyerUid'],
          isFarmerInitiated: state.uri.queryParameters['isFarmer'] == 'true',
        ),
      ),

      // ── Main Shell (Bottom Nav) ─────────────────────────────
      ShellRoute(
        builder: (context, state, child) => _MainShell(child: child),
        routes: [
          GoRoute(
            path: QyRoutes.home,
            builder: (context, state) => Consumer(
              builder: (context, ref, child) {
                final activeRole = ref.watch(activeRoleProvider);
                switch (activeRole) {
                  case UserRole.farmer:
                    return const FarmerHomeScreen();
                  case UserRole.buyer:
                    return const BuyerDashboardScreen();
                  case UserRole.logistics:
                    return const LogisticsDashboardScreen();
                  case UserRole.storageOperator:
                    return const StorageOperatorDashboardScreen();
                  case UserRole.equipmentOwner:
                    return const EquipmentOwnerDashboardScreen();
                  case UserRole.processor:
                    return const ProcessorDashboardScreen();
                  case UserRole.financier:
                    return const FinancierDashboardScreen();
                  case UserRole.government:
                    return const GovernmentDashboardScreen();
                  case UserRole.admin:
                    return const AdminDashboardScreen();
                }
              },
            ),
          ),
          GoRoute(
            path: QyRoutes.markets,
            builder: (context, state) =>
                const _PlaceholderScreen(title: 'Markets'),
            routes: [
              GoRoute(
                path: 'matches',
                builder: (context, state) =>
                    const _PlaceholderScreen(title: 'Buyer Matches'),
              ),
              GoRoute(
                path: 'demands/:demandId',
                builder: (context, state) => _PlaceholderScreen(
                  title: 'Demand: ${state.pathParameters['demandId']}',
                ),
              ),
            ],
          ),
          GoRoute(
            path: QyRoutes.aiAdvisor,
            builder: (context, state) =>
                const _PlaceholderScreen(title: 'AI Farm Advisor'),
          ),
          GoRoute(
            path: QyRoutes.calendar,
            builder: (context, state) =>
                const _PlaceholderScreen(title: 'Planting Calendar'),
          ),
          GoRoute(
            path: QyRoutes.profile,
            builder: (context, state) => const PublicProfileScreen(uid: 'dev-authenticated-user'),
          ),
        ],
      ),

      // ── Standalone Feature Routes ───────────────────────────
      GoRoute(
        path: QyRoutes.notifications,
        builder: (context, state) =>
            const _PlaceholderScreen(title: 'Notifications'),
      ),
      GoRoute(
        path: QyRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/admin/farms',
        builder: (context, state) => const AdminFarmSearchScreen(),
      ),
      GoRoute(
        path: QyRoutes.cropRecommendation,
        builder: (context, state) => CropRecommendationScreen(
          farmId: state.uri.queryParameters['farmId'] ?? '',
        ),
        routes: [
          GoRoute(
            path: 'compare',
            builder: (context, state) => CropComparisonScreen(
              crops: (state.extra as List<CropRecommendationResult>?) ?? [],
            ),
          ),
          GoRoute(
            path: ':cropId',
            builder: (context, state) => CropRecommendationDetailScreen(
              cropId: state.pathParameters['cropId']!,
              generation: state.extra as CropRecommendationGeneration?,
            ),
          ),
        ],
      ),

      // ── Planting Calendar Routes ─────────────────────────────
      GoRoute(
        path: '/farms/:farmId/calendar',
        builder: (context, state) => PlantingCalendarScreen(
          farmId: state.pathParameters['farmId'] ?? '',
        ),
        routes: [
          GoRoute(
            path: 'new',
            builder: (context, state) => CropStartDatePickerScreen(
              farmId: state.pathParameters['farmId'] ?? '',
            ),
          ),
          GoRoute(
            path: ':calendarId/task/:taskId',
            builder: (context, state) => TaskDetailScreen(
              farmId: state.pathParameters['farmId'] ?? '',
              calendarId: state.pathParameters['calendarId'] ?? '',
              taskId: state.pathParameters['taskId'] ?? '',
              calendar: state.extra as PlantingCalendar?,
            ),
          ),
          GoRoute(
            path: ':calendarId/adjust',
            builder: (context, state) => AdjustCalendarScreen(
              farmId: state.pathParameters['farmId'] ?? '',
              calendarId: state.pathParameters['calendarId'] ?? '',
              calendar: state.extra as PlantingCalendar,
            ),
          ),
        ],
      ),

      // ── Market Demand & Messaging Routes ──────────────────────
      GoRoute(
        path: '/markets/demands',
        builder: (context, state) => const BuyerDemandListScreen(),
      ),
      GoRoute(
        path: '/markets/create-demand',
        builder: (context, state) => const DemandCreationScreen(),
      ),
      GoRoute(
        path: '/markets/demand/:demandId',
        builder: (context, state) => DemandDetailScreen(
          demandId: state.pathParameters['demandId'] ?? '',
          demand: state.extra as BuyerDemand?,
        ),
      ),
      GoRoute(
        path: '/markets/my-reservations',
        builder: (context, state) => const MyReservationsScreen(),
      ),
      GoRoute(
        path: '/messaging/thread',
        builder: (context, state) => MessageThreadScreen(
          threadId: state.uri.queryParameters['threadId'] ?? 'thread-1',
          demandId: state.uri.queryParameters['demandId'],
          buyerUid: state.uri.queryParameters['buyerUid'],
        ),
      ),
      GoRoute(
        path: '/farms/:farmId/profit-calculator',
        builder: (context, state) => ProfitCalculatorScreen(
          farmId: state.pathParameters['farmId'] ?? 'farm_001',
          initialCropId: state.uri.queryParameters['cropId'] ?? 'maize',
          initialHectares: double.tryParse(state.uri.queryParameters['hectares'] ?? '') ?? 2.0,
        ),
      ),
      GoRoute(
        path: '/farms/:farmId/saved-scenarios',
        builder: (context, state) => SavedScenariosListScreen(
          farmId: state.pathParameters['farmId'] ?? 'farm_001',
        ),
      ),
      GoRoute(
        path: '/markets/browse',
        builder: (context, state) => const MarketplaceBrowseScreen(),
      ),
      GoRoute(
        path: '/farms/:farmId/create-listing',
        builder: (context, state) => ListingCreationScreen(
          farmId: state.pathParameters['farmId'] ?? 'farm_001',
        ),
      ),
      GoRoute(
        path: '/farms/:farmId/my-listings',
        builder: (context, state) => MyListingsScreen(
          farmId: state.pathParameters['farmId'] ?? 'farm_001',
        ),
      ),
      GoRoute(
        path: '/buyer/saved-listings',
        builder: (context, state) => const SavedListingsScreen(),
      ),
    ],
  );
});

// ── Router Notifier (for auth state refreshes) ────────────────

class RouterNotifier extends ChangeNotifier {
  RouterNotifier(this._ref) {
    _ref.listen(authStateProvider, (_, __) => notifyListeners());
    _ref.listen(activeRoleProvider, (_, __) => notifyListeners());
  }
  final Ref _ref;
}

// ── Main Shell ────────────────────────────────────────────────

class _MainShell extends ConsumerWidget {
  const _MainShell({required this.child});
  final Widget child;

  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/home')) return 0;
    if (location.startsWith('/crop-recommendation')) return 1;
    if (location.contains('/calendar')) return 2;
    if (location.startsWith('/markets')) return 3;
    if (location.startsWith('/profile')) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeFarmId = ref.watch(activeFarmIdProvider) ?? 'dev-farm-1';
    final selectedIndex = _calculateSelectedIndex(context);

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        indicatorColor: QyColors.primary100,
        onDestinationSelected: (index) {
          switch (index) {
            case 0:
              context.go(QyRoutes.home);
              break;
            case 1:
              context.go('${QyRoutes.cropRecommendation}?farmId=$activeFarmId');
              break;
            case 2:
              context.go('/farms/$activeFarmId/calendar');
              break;
            case 3:
              context.go('/markets/demands');
              break;
            case 4:
              context.go(QyRoutes.profile);
              break;
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: QyColors.primary900),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.eco_outlined),
            selectedIcon: Icon(Icons.eco_rounded, color: QyColors.primary900),
            label: 'Crop Engine',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded, color: QyColors.primary900),
            label: 'Calendar',
          ),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront_rounded, color: QyColors.primary900),
            label: 'Markets',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded, color: QyColors.primary900),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

// ── Placeholder Screens (replaced per feature loop) ──────────

class _SplashPlaceholder extends StatelessWidget {
  const _SplashPlaceholder();

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
}

class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Center(
          child: Text(title, style: Theme.of(context).textTheme.headlineMedium),
        ),
      );
}
