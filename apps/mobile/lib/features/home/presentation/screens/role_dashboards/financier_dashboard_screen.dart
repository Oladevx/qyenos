// QYENOS — Home Presentation: FinancierDashboardScreen
// Dedicated operational dashboard for Financial Institutions (credit scoring, loan portfolio, crop insurance).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:qyenos/core/di/app_providers.dart';
import 'package:qyenos/core/routing/app_router.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/auth/domain/models/user_role.dart';

class FinancierDashboardScreen extends ConsumerWidget {
  const FinancierDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AgriFinance & Risk Control Center'),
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
                          'AgriBank & Input Capital',
                          style: QyTextStyles.headlineSmall.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: QyColors.success, borderRadius: QyRadius.smAll),
                          child: const Text('PORTFOLIO NPL: 1.8%', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: QySpacing.xs),
                    const Text('Input Credit Facilities & Parametric Crop Insurance', style: TextStyle(color: QyColors.primary200)),
                  ],
                ),
              ),
              const SizedBox(height: QySpacing.lg),

              // Portfolio Metrics
              Row(
                children: [
                  Expanded(
                    child: _metricCard('Active Capital', '₦145M', Icons.account_balance_outlined, QyColors.primary700),
                  ),
                  const SizedBox(width: QySpacing.md),
                  Expanded(
                    child: _metricCard('Repayment Rate', '98.2%', Icons.trending_up_outlined, QyColors.success),
                  ),
                  const SizedBox(width: QySpacing.md),
                  Expanded(
                    child: _metricCard('Pending Underwrites', '14', Icons.assignment_outlined, QyColors.accent700),
                  ),
                ],
              ),
              const SizedBox(height: QySpacing.xl),

              // Credit Underwriting Applications
              Text('Pending Credit & Insurance Applications', style: QyTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: QySpacing.md),

              _creditCard('Kaduna Grain Farmers Co-op (42 Farmers)', 'Requested: ₦18,500,000 (Input Credit)', 'AI Risk Score: 88 (Low Risk) • Contract Backed'),
              const SizedBox(height: QySpacing.sm),
              _creditCard('Zaria Vegetable Cluster (15 Farmers)', 'Requested: ₦6,200,000 (Drip Irrigation Loan)', 'AI Risk Score: 76 (Moderate Risk) • Drought Insurance Included'),
              const SizedBox(height: QySpacing.xl),

              // Actions
              Text('AgriFinance Actions', style: QyTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: QySpacing.md),

              _actionTile(
                context,
                title: 'Review Farm Contracts for Underwriting',
                subtitle: 'Examine verified forward supply contracts for collateralized financing.',
                icon: Icons.handshake_outlined,
                onTap: () => context.push('/contracts/my-contracts'),
              ),
              const SizedBox(height: QySpacing.md),

              _actionTile(
                context,
                title: 'Explore Regional Producer Profiles',
                subtitle: 'Assess farm locations, yield histories & reliability scores.',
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

  Widget _creditCard(String title, String subtitle, String status) {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(backgroundColor: QyColors.primary100, child: Icon(Icons.account_balance, color: QyColors.primary700)),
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
