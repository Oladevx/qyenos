// QYENOS — Home Presentation: GovernmentDashboardScreen
// Dedicated operational dashboard for Government & Policy Researchers (yield forecasts, regional soil analytics, food security).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:qyenos/core/di/app_providers.dart';
import 'package:qyenos/core/routing/app_router.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/auth/domain/models/user_role.dart';

class GovernmentDashboardScreen extends ConsumerWidget {
  const GovernmentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Government & Regional Agronomic Analytics'),
        actions: [
          PopupMenuButton<UserRole>(
            icon: const Icon(Icons.swap_horiz, color: QyColors.primary900),
            tooltip: 'Switch Operating Mode',
            onSelected: (role) async {
              await ref.read(activeRoleProvider.notifier).setRole(role);
              if (context.mounted) context.go(QyRoutes.home);
            },
            itemBuilder: (ctx) => UserRole.values.map((role) {
              return PopupMenuItem(
                value: role,
                child: Row(
                  children: [
                    Text('${role.iconAsset} '),
                    Text(role.displayName),
                  ],
                ),
              );
            }).toList(),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(QySpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card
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
                          'Federal Ministry of Agriculture & Research',
                          style: QyTextStyles.headlineSmall.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: QyColors.success, borderRadius: QyRadius.smAll),
                          child: const Text('STATUS: NORMAL HARVEST', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: QySpacing.xs),
                    const Text('Regional Yield Forecasting & Food Security Intelligence', style: TextStyle(color: QyColors.primary200)),
                  ],
                ),
              ),
              const SizedBox(height: QySpacing.lg),

              // Regional Yield Metrics
              Row(
                children: [
                  Expanded(
                    child: _metricCard('Forecast Yield', '4.2M Tons', Icons.show_chart, QyColors.primary700),
                  ),
                  const SizedBox(width: QySpacing.md),
                  Expanded(
                    child: _metricCard('Tracked Farms', '18,450', Icons.map_outlined, QyColors.info),
                  ),
                  const SizedBox(width: QySpacing.md),
                  Expanded(
                    child: _metricCard('Rainfall Index', '+12% Anomaly', Icons.thunderstorm_outlined, QyColors.success),
                  ),
                ],
              ),
              const SizedBox(height: QySpacing.xl),

              // State-by-State Crop Production Highlights
              Text('Regional Commodity Production Monitoring', style: QyTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: QySpacing.md),

              _regionCard('Kaduna State (Zone 1)', 'Maize & Soybeans • 94% Planting Completed', 'Soil Moisture: Optimal • Pest Risk: Low'),
              const SizedBox(height: QySpacing.sm),
              _regionCard('Kano State (Zone 2)', 'Rice & Tomatoes • 88% Irrigation Covered', 'Soil pH: 6.4 Avg • Price Index: Stable'),
              const SizedBox(height: QySpacing.xl),

              // Policy Actions
              Text('Policy & Intelligence Actions', style: QyTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: QySpacing.md),

              _actionTile(
                context,
                title: 'Regional Produce Market Intel',
                subtitle: 'Monitor live farm listings and buyer commodity demands nationwide.',
                icon: Icons.storefront_outlined,
                onTap: () => context.push('/markets/browse'),
              ),
              const SizedBox(height: QySpacing.md),

              _actionTile(
                context,
                title: 'Contract Farming Trade Monitor',
                subtitle: 'Audit commercial trade volume and contract compliance across states.',
                icon: Icons.handshake_outlined,
                onTap: () => context.push('/contracts/my-contracts'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _metricCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(QySpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: QyRadius.mdAll,
        border: Border.all(color: QyColors.neutral200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(value, style: QyTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold)),
          Text(label, style: QyTextStyles.bodySmall.copyWith(color: QyColors.neutral600)),
        ],
      ),
    );
  }

  Widget _regionCard(String title, String subtitle, String status) {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(backgroundColor: QyColors.primary100, child: Icon(Icons.public, color: QyColors.primary700)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('$subtitle\n$status', style: const TextStyle(fontSize: 12)),
      ),
    );
  }

  Widget _actionTile(BuildContext context, {required String title, required String subtitle, required IconData icon, required VoidCallback onTap}) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(backgroundColor: QyColors.primary100, child: Icon(icon, color: QyColors.primary700)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
