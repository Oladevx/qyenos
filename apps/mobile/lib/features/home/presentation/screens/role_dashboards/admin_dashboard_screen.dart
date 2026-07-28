// QYENOS — Home Presentation: AdminDashboardScreen
// Dedicated operational dashboard for Administrators & System Operations.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:qyenos/core/di/app_providers.dart';
import 'package:qyenos/core/routing/app_router.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/auth/domain/models/user_role.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('System Operations & Admin Center'),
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
                          'QYENOS Admin Command Center',
                          style: QyTextStyles.headlineSmall.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: QyColors.success, borderRadius: QyRadius.smAll),
                          child: const Text('ALL SYSTEMS HEALTHY', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: QySpacing.xs),
                    const Text('User Verifications, Security Audits & Dispute Resolution Desk', style: TextStyle(color: QyColors.primary200)),
                  ],
                ),
              ),
              const SizedBox(height: QySpacing.lg),

              // System Health Metrics
              Row(
                children: [
                  Expanded(
                    child: _metricCard('Users Active', '24,150', Icons.people_outline, QyColors.primary700),
                  ),
                  const SizedBox(width: QySpacing.md),
                  Expanded(
                    child: _metricCard('Verifications Queue', '8', Icons.fact_check_outlined, QyColors.accent700),
                  ),
                  const SizedBox(width: QySpacing.md),
                  Expanded(
                    child: _metricCard('Open Disputes', '2', Icons.flag_outlined, QyColors.error),
                  ),
                ],
              ),
              const SizedBox(height: QySpacing.xl),

              // Platform Moderation & Verification Queue
              Text('Pending Operational Actions', style: QyTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: QySpacing.md),

              _adminTaskCard('Identity Verification: Alhassan Produce Ltd', 'Business Reg: RC-148902 • Submitted NIN & CAC', 'Requires Document Verification'),
              const SizedBox(height: QySpacing.sm),
              _adminTaskCard('Contract Dispute Desk', 'Dispute #disp_8921 • Milestone #2 Quality Disagreement', 'Requires Admin Review'),
              const SizedBox(height: QySpacing.xl),

              // Actions
              Text('Admin Operations', style: QyTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: QySpacing.md),

              _actionTile(
                context,
                title: 'Contract Dispute Resolution Desk',
                subtitle: 'Review & mediate active contract disputes between buyers and farmers.',
                icon: Icons.gavel_outlined,
                onTap: () => context.push('/contracts/my-contracts'),
              ),
              const SizedBox(height: QySpacing.md),

              _actionTile(
                context,
                title: 'Audit Produce Marketplace',
                subtitle: 'Inspect published listings, price ranges & platform moderation.',
                icon: Icons.storefront_outlined,
                onTap: () => context.push('/markets/browse'),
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

  Widget _adminTaskCard(String title, String subtitle, String status) {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(backgroundColor: QyColors.primary100, child: Icon(Icons.admin_panel_settings, color: QyColors.primary700)),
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
