// QYENOS — Buyer Presentation Screens: BuyerDashboardScreen
// Loop 108: Central home dashboard for buyer accounts with coming-soon tiles and business metrics.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/buyer/domain/entities/buyer_type.dart';
import 'package:qyenos/features/buyer/presentation/providers/buyer_providers.dart';
import 'package:qyenos/features/buyer/presentation/screens/buyer_business_verification_screen.dart';
import 'package:qyenos/features/buyer/presentation/screens/buyer_profile_edit_screen.dart';
import 'package:qyenos/features/buyer/presentation/screens/buyer_team_management_screen.dart';
import 'package:qyenos/features/buyer/presentation/widgets/purchase_history_summary_card.dart';
import 'package:qyenos/features/buyer/presentation/widgets/reliability_score_display.dart';
import 'package:qyenos/features/profile/presentation/widgets/verification_badge.dart';

class BuyerDashboardScreen extends ConsumerWidget {
  const BuyerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final buyerProfileAsync = ref.watch(buyerProfileProvider);
    final buyerProfile = buyerProfileAsync.value;

    final businessName = buyerProfile?.businessName ?? 'My Buyer Business';
    final typeName = buyerProfile?.type.displayName ?? 'Supermarket / Retail';
    final verificationStatus = buyerProfile?.businessVerificationStatus;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buyer Operating Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.group_outlined),
            tooltip: 'Team Members',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const BuyerTeamManagementScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Business Profile',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const BuyerProfileEditScreen()),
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
                        Expanded(
                          child: Text(
                            businessName,
                            style: QyTextStyles.headlineSmall.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (verificationStatus != null)
                          VerificationBadge(status: verificationStatus),
                      ],
                    ),
                    const SizedBox(height: QySpacing.xs),
                    Text(
                      typeName,
                      style: const TextStyle(color: QyColors.primary200),
                    ),
                    const SizedBox(height: QySpacing.md),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: QyColors.primary200),
                      ),
                      icon: const Icon(Icons.verified_user_outlined, size: 16),
                      label: const Text('Verify Business Documents'),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const BuyerBusinessVerificationScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: QySpacing.lg),

              // Reliability Score Metric
              ReliabilityScoreDisplay(
                completedTransactions: buyerProfile?.completedTransactions ?? 0,
                reliabilityScore: buyerProfile?.reliabilityScore,
                averagePaymentTimeDays: buyerProfile?.averagePaymentTimeDays,
              ),
              const SizedBox(height: QySpacing.lg),

              // Purchase History Summary
              PurchaseHistorySummaryCard(
                completedPurchasesCount: buyerProfile?.completedTransactions ?? 0,
              ),
              const SizedBox(height: QySpacing.xl),

              // Feature Navigation Grid
              Text(
                'Marketplace Actions',
                style: QyTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: QySpacing.md),
              _buildFeatureTile(
                context,
                title: 'Post Produce Demand Request',
                subtitle: 'Specify crop quantities, required quality grade, and target delivery date.',
                icon: Icons.add_shopping_cart,
                badgeText: 'Coming in Loop 197',
              ),
              const SizedBox(height: QySpacing.md),
              _buildFeatureTile(
                context,
                title: 'Browse Farmer Produce Listings',
                subtitle: 'Explore available harvest batches from verified regional farms.',
                icon: Icons.storefront_outlined,
                badgeText: 'LIVE',
                onTapOverride: () {
                  Navigator.of(context).pushNamed('/markets/browse');
                },
              ),
              const SizedBox(height: QySpacing.md),
              _buildFeatureTile(
                context,
                title: 'My Contract Farming Agreements',
                subtitle: 'Manage active forward contracts with partner farm cooperatives.',
                icon: Icons.handshake_outlined,
                badgeText: 'Coming in Loop 289',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required String badgeText,
    VoidCallback? onTapOverride,
  }) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: QyColors.primary100,
          child: Icon(icon, color: QyColors.primary700),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: QySpacing.sm, vertical: 4),
          decoration: BoxDecoration(
            color: badgeText == 'LIVE' ? QyColors.primary100 : QyColors.neutral200,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            badgeText,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: badgeText == 'LIVE' ? QyColors.primary900 : QyColors.neutral700,
            ),
          ),
        ),
        onTap: onTapOverride ??
            () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$title ($badgeText)')),
              );
            },
      ),
    );
  }
}
