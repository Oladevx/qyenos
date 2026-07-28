// QYENOS — Home Presentation Screens: FarmerHomeScreen
// Farmer central operational dashboard integrating active farm, weather home widget, soil summary, and feature shortcuts.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:qyenos/core/di/app_providers.dart';
import 'package:qyenos/core/routing/app_router.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/auth/domain/models/user_role.dart';
import 'package:qyenos/features/farm/domain/entities/farm.dart';
import 'package:qyenos/features/farm/domain/entities/farm_type.dart';
import 'package:qyenos/features/farm/presentation/providers/farm_providers.dart';
import 'package:qyenos/features/farm/presentation/screens/farm_detail_screen.dart';
import 'package:qyenos/features/farm/presentation/widgets/farm_boundary_display.dart';
import 'package:qyenos/features/soil/presentation/screens/soil_profile_screen.dart';
import 'package:qyenos/features/weather/presentation/widgets/weather_home_widget.dart';

class FarmerHomeScreen extends ConsumerWidget {
  const FarmerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeFarmId = ref.watch(activeFarmIdProvider) ?? 'dev-farm-1';
    final farmsAsync = ref.watch(farmsListProvider);
    final authState = ref.watch(authStateProvider);
    final user = authState.value;
    final displayName = user != null ? 'Farmer' : 'Guest Farmer';

    final farmList = farmsAsync.value ?? [];
    final activeFarm = farmList.firstWhere(
      (f) => f.id == activeFarmId,
      orElse: () => Farm(
        id: 'dev-farm-1',
        ownerUid: 'dev-user',
        name: 'My Central Farm',
        type: FarmType.smallholder,
        sizeHectares: 12.5,
        lat: 9.0765,
        lng: 7.3986,
        geohash: 's301234',
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('QYENOS Operating Base'),
        actions: [
          PopupMenuButton<UserRole>(
            icon: const Icon(Icons.swap_horiz, color: QyColors.primary900),
            tooltip: 'Switch Operating Mode',
            onSelected: (role) async {
              await ref.read(activeRoleProvider.notifier).setRole(role);
              if (context.mounted) {
                context.go(QyRoutes.home);
              }
            },
            itemBuilder: (ctx) => [
              const PopupMenuItem(
                value: UserRole.farmer,
                child: Row(
                  children: [
                    Text('🌾 '),
                    Text('Farmer Operating View (Active)'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: UserRole.buyer,
                child: Row(
                  children: [
                    Text('🏪 '),
                    Text('Switch to Buyer Operating View'),
                  ],
                ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Notifications: No unread alerts')),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(QySpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome back, $displayName 👋',
                        style: QyTextStyles.headlineSmall.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Active Field Operational Overview',
                        style: TextStyle(color: QyColors.neutral600, fontSize: 12),
                      ),
                    ],
                  ),
                  CircleAvatar(
                    backgroundColor: QyColors.primary100,
                    child: const Icon(Icons.person, color: QyColors.primary700),
                  ),
                ],
              ),
              const SizedBox(height: QySpacing.lg),

              // Active Farm Summary Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(QySpacing.lg),
                decoration: BoxDecoration(
                  color: QyColors.primary900,
                  borderRadius: QyRadius.lgAll,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          activeFarm.name,
                          style: QyTextStyles.titleLarge.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: QyColors.primary700,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            activeFarm.type.displayName,
                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: QySpacing.xs),
                    Text(
                      'Size: ${activeFarm.sizeHectares.toStringAsFixed(1)} ha • Geohash: ${activeFarm.geohash}',
                      style: const TextStyle(color: QyColors.primary200, fontSize: 12),
                    ),
                    const SizedBox(height: QySpacing.md),
                    SizedBox(
                      height: 120,
                      child: ClipRRect(
                        borderRadius: QyRadius.mdAll,
                        child: FarmBoundaryDisplay.thumbnail(farm: activeFarm),
                      ),
                    ),
                    const SizedBox(height: QySpacing.md),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: QyColors.primary200),
                      ),
                      icon: const Icon(Icons.open_in_new, size: 16),
                      label: const Text('Manage Farm & Boundaries'),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => FarmDetailScreen(farmId: activeFarm.id),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: QySpacing.lg),

              // Weather Home Widget (Loop 139)
              Text(
                'Today\'s Weather Advisory',
                style: QyTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: QySpacing.xs),
              const WeatherHomeWidget(),
              const SizedBox(height: QySpacing.lg),

              // Soil Summary Shortcut
              Text(
                'Soil Intelligence',
                style: QyTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: QySpacing.xs),
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: QyColors.primary100,
                    child: Icon(Icons.landscape, color: QyColors.primary700),
                  ),
                  title: const Text('Farm Soil Health & pH', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('pH: 6.2 (Slightly Acidic) • NPK: Optimal'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => const SoilProfileScreen()),
                    );
                  },
                ),
              ),
              const SizedBox(height: QySpacing.lg),

              // AI Farming Engines Section
              Text(
                'AI Farming Engines',
                style: QyTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: QySpacing.xs),

              // Crop Recommendation Engine Card
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: QyRadius.mdAll),
                child: Container(
                  padding: const EdgeInsets.all(QySpacing.md),
                  decoration: BoxDecoration(
                    borderRadius: QyRadius.mdAll,
                    gradient: LinearGradient(
                      colors: [
                        QyColors.primary50,
                        Colors.white,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: QyColors.primary900,
                            child: const Icon(Icons.eco_rounded, color: Colors.white),
                          ),
                          const SizedBox(width: QySpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Crop Recommendation Engine',
                                  style: QyTextStyles.titleSmall.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: QyColors.primary900,
                                  ),
                                ),
                                const Text(
                                  'What should I plant for max profit?',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: QyColors.neutral600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: QySpacing.sm),
                      const Text(
                        'AI agronomic matching analyzing your location, soil chemistry, historical yields & real-time market prices.',
                        style: TextStyle(fontSize: 12, color: Color(0xFF4B5563), height: 1.4),
                      ),
                      const SizedBox(height: QySpacing.sm),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: QyColors.primary900,
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.auto_awesome, size: 16),
                          label: const Text('Get Crop Recommendations'),
                          onPressed: () {
                            context.go('${QyRoutes.cropRecommendation}?farmId=$activeFarmId');
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: QySpacing.md),

              // Planting Calendar Card
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: QyRadius.mdAll),
                child: Container(
                  padding: const EdgeInsets.all(QySpacing.md),
                  decoration: BoxDecoration(
                    borderRadius: QyRadius.mdAll,
                    gradient: LinearGradient(
                      colors: [
                        QyColors.accent50,
                        Colors.white,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: QyColors.accent700,
                            child: const Icon(Icons.calendar_month_rounded, color: Colors.white),
                          ),
                          const SizedBox(width: QySpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Planting & Task Calendar',
                                  style: QyTextStyles.titleSmall.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF92400E),
                                  ),
                                ),
                                const Text(
                                  'When should I plant & what to do next?',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: QyColors.neutral600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: QySpacing.sm),
                      const Text(
                        'Day-by-day dated cultivation schedule derived from crop reference data with weather risk alerts.',
                        style: TextStyle(fontSize: 12, color: Color(0xFF4B5563), height: 1.4),
                      ),
                      const SizedBox(height: QySpacing.sm),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: QyColors.accent700,
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.calendar_today_rounded, size: 16),
                          label: const Text('Open Planting Calendar'),
                          onPressed: () {
                            context.go('/farms/$activeFarmId/calendar');
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: QySpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}
