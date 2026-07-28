// QYENOS — Home Presentation: EquipmentOwnerDashboardScreen
// Dedicated operational dashboard for Equipment Owners (tractor fleet, rental bookings, maintenance).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:qyenos/core/di/app_providers.dart';
import 'package:qyenos/core/routing/app_router.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/auth/domain/models/user_role.dart';

class EquipmentOwnerDashboardScreen extends ConsumerWidget {
  const EquipmentOwnerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Equipment & Machinery Hub'),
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
                          'AgriMachinery Fleet Hub',
                          style: QyTextStyles.headlineSmall.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: QyColors.accent700, borderRadius: QyRadius.smAll),
                          child: const Text('FLEET: 8 TRACTORS', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: QySpacing.xs),
                    const Text('Tractors, Combine Harvesters & Tillage Equipment Leasing', style: TextStyle(color: QyColors.primary200)),
                  ],
                ),
              ),
              const SizedBox(height: QySpacing.lg),

              // Fleet Status Metrics
              Row(
                children: [
                  Expanded(
                    child: _metricCard('Leased Out', '5 Units', Icons.agriculture, QyColors.primary700),
                  ),
                  const SizedBox(width: QySpacing.md),
                  Expanded(
                    child: _metricCard('Available', '3 Units', Icons.check_circle_outline, QyColors.success),
                  ),
                  const SizedBox(width: QySpacing.md),
                  Expanded(
                    child: _metricCard('Maintenance', '1 Unit', Icons.build_outlined, QyColors.error),
                  ),
                ],
              ),
              const SizedBox(height: QySpacing.xl),

              // Active Rental Bookings
              Text('Active Tillage & Harvesting Bookings', style: QyTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: QySpacing.md),

              _bookingCard('MF 375 Tractor (75 HP)', 'Client: Ibrahim Farms (15 Hectares Ploughing)', '₦45,000 / Hectare • Active in Zaria'),
              const SizedBox(height: QySpacing.sm),
              _bookingCard('John Deere 5075E (75 HP)', 'Client: Danladi Co-op (Harvesting)', '₦60,000 / Day • Scheduled Tomorrow'),
              const SizedBox(height: QySpacing.xl),

              // Actions
              Text('Machinery Management Actions', style: QyTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: QySpacing.md),

              _actionTile(
                context,
                title: 'Browse Farm Operations',
                subtitle: 'Find regional farms requiring mechanization services.',
                icon: Icons.map_outlined,
                onTap: () => context.push('/markets/browse'),
              ),
              const SizedBox(height: QySpacing.md),

              _actionTile(
                context,
                title: 'Leasing & Service Contracts',
                subtitle: 'Manage long-term equipment lease agreements.',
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

  Widget _bookingCard(String title, String subtitle, String status) {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(backgroundColor: QyColors.primary100, child: Icon(Icons.agriculture, color: QyColors.primary700)),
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
