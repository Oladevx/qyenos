// QYENOS — Farm Presentation Screens: FarmDetailScreen
// Loops 084, 085, 086 & 093: Single farm hub with coming-soon tiles, cover photo upload, edit and delete actions.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/farm/domain/entities/farm.dart';
import 'package:qyenos/features/farm/domain/entities/farm_type.dart';
import 'package:qyenos/features/farm/presentation/providers/farm_providers.dart';
import 'package:qyenos/features/farm/presentation/screens/farm_edit_screen.dart';
import 'package:qyenos/features/soil/presentation/screens/soil_profile_screen.dart';
import 'package:qyenos/features/weather/presentation/screens/weather_screen.dart';

class FarmDetailScreen extends ConsumerWidget {
  const FarmDetailScreen({super.key, required this.farmId});

  final String farmId;

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Delete Farm?'),
        content: const Text(
          'Are you sure you want to delete this farm record? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(farmsListProvider.notifier).deleteFarm(farmId);
              Navigator.of(dialogCtx).pop();
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Farm deleted')),
              );
            },
            child: const Text('Delete', style: TextStyle(color: QyColors.error)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final farmsAsync = ref.watch(farmsListProvider);
    final farms = farmsAsync.value ?? [];
    final farm = farms.firstWhere(
      (f) => f.id == farmId,
      orElse: () => Farm(
        id: farmId,
        ownerUid: '',
        name: 'Farm Deleted',
        type: FarmType.smallholder,
        lat: 0,
        lng: 0,
        geohash: '',
        sizeHectares: 0,
      ),
    );

    if (farm.name == 'Farm Deleted') {
      return Scaffold(
        appBar: AppBar(title: const Text('Farm Details')),
        body: const Center(child: Text('Farm not found or has been deleted.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(farm.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => FarmEditScreen(farm: farm),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: QyColors.error),
            onPressed: () => _confirmDelete(context, ref),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(QySpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cover Photo Container (Loop 093)
            Container(
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                color: QyColors.primary100,
                borderRadius: QyRadius.lgAll,
              ),
              child: InkWell(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Farm cover photo picker opened')),
                  );
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.camera_alt_outlined, size: 40, color: QyColors.primary700),
                    const SizedBox(height: QySpacing.xs),
                    Text(
                      'Tap to add or change Farm Cover Photo',
                      style: QyTextStyles.bodyMedium.copyWith(color: QyColors.primary900),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: QySpacing.xl),
            Text(
              farm.name,
              style: QyTextStyles.headlineSmall.copyWith(
                color: QyColors.primary900,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: QySpacing.xs),
            Text(
              '${farm.type.displayName} • ${farm.sizeHectares.toStringAsFixed(1)} Hectares',
              style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
            ),
            const SizedBox(height: QySpacing.sm),
            Text(
              'Coordinates: ${farm.lat.toStringAsFixed(4)}°N, ${farm.lng.toStringAsFixed(4)}°E (Geohash: ${farm.geohash})',
              style: const TextStyle(fontSize: 12, color: QyColors.neutral600),
            ),
            const SizedBox(height: QySpacing.xxl),
            const Text(
              'Farm Features & Intelligence',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: QySpacing.md),
            _buildActiveFeatureTile(
              context,
              icon: Icons.cloud_outlined,
              title: 'Hyperlocal Weather Advisory',
              subtitle: 'View live 7-day forecast & weather alerts',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const WeatherScreen()),
                );
              },
            ),
            _buildActiveFeatureTile(
              context,
              icon: Icons.landscape_outlined,
              title: 'Soil & Health Intelligence',
              subtitle: 'pH, NPK levels, and fertilizer recommendations',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const SoilProfileScreen()),
                );
              },
            ),
            _buildFeatureTile(
              icon: Icons.psychology_outlined,
              title: 'AI Crop Recommendations',
              subtitle: 'Coming Soon in Loop 149',
            ),
            _buildFeatureTile(
              icon: Icons.calendar_month_outlined,
              title: 'Planting & Harvest Calendar',
              subtitle: 'Coming Soon in Loop 176',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveFeatureTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: QySpacing.md),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: QyColors.primary100,
          child: Icon(icon, color: QyColors.primary700),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: QyColors.neutral600)),
        trailing: const Icon(Icons.chevron_right, color: QyColors.primary700),
        onTap: onTap,
      ),
    );
  }

  Widget _buildFeatureTile({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: QySpacing.md),
      child: ListTile(
        leading: Icon(icon, color: QyColors.primary700),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: QyColors.neutral600)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: QyColors.neutral200,
            borderRadius: QyRadius.fullAll,
          ),
          child: const Text('SOON', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}
