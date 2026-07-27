// QYENOS — Home Presentation Screens: FarmerHomeScreen
// Farmer central operational dashboard integrating active farm, weather home widget, soil summary, and feature shortcuts.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/di/app_providers.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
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
            ],
          ),
        ),
      ),
    );
  }
}
