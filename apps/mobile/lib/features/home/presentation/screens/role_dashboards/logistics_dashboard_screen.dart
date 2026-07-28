// QYENOS — Home Presentation: LogisticsDashboardScreen
// Dedicated operational dashboard for Logistics Providers (fleet management, trip dispatching, crop transport requests).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:qyenos/core/di/app_providers.dart';
import 'package:qyenos/core/routing/app_router.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/auth/domain/models/user_role.dart';

class LogisticsDashboardScreen extends ConsumerWidget {
  const LogisticsDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Logistics & Fleet Operating Base'),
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
              // Header Banner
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
                          'Kano-Kaduna Transit Hub',
                          style: QyTextStyles.headlineSmall.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: QyColors.accent700, borderRadius: QyRadius.smAll),
                          child: const Text('ACTIVE FLEET: 14 TRUCKS', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: QySpacing.xs),
                    const Text('Heavy Cargo & Refrigerated Transport Solutions', style: TextStyle(color: QyColors.primary200)),
                  ],
                ),
              ),
              const SizedBox(height: QySpacing.lg),

              // Operational Metrics Grid
              Row(
                children: [
                  Expanded(
                    child: _metricCard('Active Trips', '6', Icons.local_shipping_outlined, QyColors.primary700),
                  ),
                  const SizedBox(width: QySpacing.md),
                  Expanded(
                    child: _metricCard('Pending Requests', '11', Icons.pending_actions_outlined, QyColors.accent700),
                  ),
                  const SizedBox(width: QySpacing.md),
                  Expanded(
                    child: _metricCard('Volume Moved', '145 Tons', Icons.inventory_2_outlined, QyColors.info),
                  ),
                ],
              ),
              const SizedBox(height: QySpacing.xl),

              // Active Transport Requests
              Text('Available Harvest Pickup Jobs', style: QyTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: QySpacing.md),

              _jobCard(
                context,
                title: 'Maize Transport (25 Tons)',
                route: 'Zaria, Kaduna ➔ Dawanau Market, Kano',
                pickupDate: 'Tomorrow, 08:00 AM',
                payRate: '₦350,000',
              ),
              const SizedBox(height: QySpacing.md),

              _jobCard(
                context,
                title: 'Cold Chain Tomato Shipment (10 Tons)',
                route: 'Jos, Plateau ➔ Mile 12, Lagos',
                pickupDate: 'Thursday, 06:00 AM',
                payRate: '₦620,000 (Refrigerated)',
              ),
              const SizedBox(height: QySpacing.xl),

              // Operational Actions
              Text('Logistics Management Actions', style: QyTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: QySpacing.md),

              _actionTile(
                context,
                title: 'Browse Farm Harvest Locations',
                subtitle: 'Find ready produce batches needing regional transportation.',
                icon: Icons.map_outlined,
                onTap: () => context.push('/markets/browse'),
              ),
              const SizedBox(height: QySpacing.md),

              _actionTile(
                context,
                title: 'Contract Transport Agreements',
                subtitle: 'Review & sign structured haulage contracts with aggregators.',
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

  Widget _jobCard(BuildContext context, {required String title, required String route, required String pickupDate, required String payRate}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(QySpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(payRate, style: const TextStyle(color: QyColors.primary900, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 4),
            Text(route, style: QyTextStyles.bodySmall),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.schedule, size: 12, color: QyColors.neutral600),
                const SizedBox(width: 4),
                Text(pickupDate, style: QyTextStyles.bodySmall.copyWith(color: QyColors.neutral600)),
              ],
            ),
          ],
        ),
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
