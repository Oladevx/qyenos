// QYENOS — Home Presentation: ProcessorDashboardScreen
// Dedicated operational dashboard for Food Processors (bulk commodity sourcing, factory intake, processing contracts).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:qyenos/core/di/app_providers.dart';
import 'package:qyenos/core/routing/app_router.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/auth/domain/models/user_role.dart';

class ProcessorDashboardScreen extends ConsumerWidget {
  const ProcessorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agro-Processor Procurement Base'),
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
                          'Northern Mills & Processing Ltd',
                          style: QyTextStyles.headlineSmall.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: QyColors.accent700, borderRadius: QyRadius.smAll),
                          child: const Text('FACTORY CAPACITY: 500 TONS/DAY', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: QySpacing.xs),
                    const Text('Industrial Grain Flour Milling & Oilseed Extraction', style: TextStyle(color: QyColors.primary200)),
                  ],
                ),
              ),
              const SizedBox(height: QySpacing.lg),

              // Sourcing Pipeline Metrics
              Row(
                children: [
                  Expanded(
                    child: _metricCard('Monthly Target', '1,500 Tons', Icons.factory_outlined, QyColors.primary700),
                  ),
                  const SizedBox(width: QySpacing.md),
                  Expanded(
                    child: _metricCard('Procured', '1,120 Tons', Icons.check_circle_outline, QyColors.success),
                  ),
                  const SizedBox(width: QySpacing.md),
                  Expanded(
                    child: _metricCard('Gap Needed', '380 Tons', Icons.hourglass_top_outlined, QyColors.accent700),
                  ),
                ],
              ),
              const SizedBox(height: QySpacing.xl),

              // Active Bulk Demands & Procurement
              Text('Active Commodity Sourcing Requirements', style: QyTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: QySpacing.md),

              _procurementCard('Industrial Grade Maize (Grade A)', 'Target: 500 Tons • Received: 320 Tons', 'Max Moisture: 12.5% • Price: ₦195/kg'),
              const SizedBox(height: QySpacing.sm),
              _procurementCard('Paddy Rice (Faro 44 / Long Grain)', 'Target: 250 Tons • Received: 180 Tons', 'Impurity: <1.5% • Price: ₦240/kg'),
              const SizedBox(height: QySpacing.xl),

              // Actions
              Text('Procurement & Factory Actions', style: QyTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: QySpacing.md),

              _actionTile(
                context,
                title: 'Post Bulk Commodity Demand Request',
                subtitle: 'Issue formal industrial procurement specifications to regional farm co-ops.',
                icon: Icons.add_shopping_cart,
                onTap: () => context.push('/markets/demands/new'),
              ),
              const SizedBox(height: QySpacing.md),

              _actionTile(
                context,
                title: 'Browse Direct Farm Batches',
                subtitle: 'Source raw agricultural commodities directly from verified regional producers.',
                icon: Icons.storefront_outlined,
                onTap: () => context.push('/markets/browse'),
              ),
              const SizedBox(height: QySpacing.md),

              _actionTile(
                context,
                title: 'Forward Supply Contracts',
                subtitle: 'Manage long-term supply contracts & milestone deliveries with farmer groups.',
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

  Widget _procurementCard(String title, String subtitle, String status) {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(backgroundColor: QyColors.primary100, child: Icon(Icons.precision_manufacturing, color: QyColors.primary700)),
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
