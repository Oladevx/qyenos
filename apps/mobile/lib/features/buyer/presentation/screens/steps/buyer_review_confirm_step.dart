// QYENOS — Buyer Onboarding Steps: BuyerReviewConfirmStep
// Loop 105: Final review checkpoint committing BuyerDraft into persisted BuyerProfile.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/di/app_providers.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/core/widgets/qy_button.dart';
import 'package:qyenos/features/buyer/domain/entities/buyer_profile.dart';
import 'package:qyenos/features/buyer/domain/entities/buyer_type.dart';
import 'package:qyenos/features/buyer/presentation/providers/buyer_providers.dart';

class BuyerReviewConfirmStep extends ConsumerStatefulWidget {
  const BuyerReviewConfirmStep({
    super.key,
    required this.onConfirmed,
    required this.onJumpToStep,
  });

  final VoidCallback onConfirmed;
  final ValueChanged<int> onJumpToStep;

  @override
  ConsumerState<BuyerReviewConfirmStep> createState() => _BuyerReviewConfirmStepState();
}

class _BuyerReviewConfirmStepState extends ConsumerState<BuyerReviewConfirmStep> {
  bool _isSubmitting = false;

  Future<void> _submitBuyerProfile() async {
    setState(() => _isSubmitting = true);
    final draft = ref.read(buyerDraftProvider);

    final profile = BuyerProfile(
      uid: 'dev-authenticated-user',
      type: draft.type,
      otherTypeDescription: draft.otherTypeDescription,
      businessName: draft.businessName.isNotEmpty ? draft.businessName : 'My Buyer Business',
      businessDescription: draft.businessDescription,
      registrationNumber: draft.registrationNumber,
      primaryContactName: draft.primaryContactName,
      lat: draft.lat,
      lng: draft.lng,
      sourcingRadiusKm: draft.sourcingRadiusKm,
      geohash: draft.geohash,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await ref.read(buyerProfileProvider.notifier).saveBuyerProfile(profile);
    ref.read(buyerDraftProvider.notifier).reset();
    ref.read(onboardingCompletedProvider.notifier).state = true;

    if (!mounted) return;
    setState(() => _isSubmitting = false);
    widget.onConfirmed();
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(buyerDraftProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(QySpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Review Business Setup',
            style: QyTextStyles.headlineMedium.copyWith(color: QyColors.primary900),
          ),
          const SizedBox(height: QySpacing.xs),
          Text(
            'Please verify your business profile details before finalizing onboarding.',
            style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
          ),
          const SizedBox(height: QySpacing.xxl),
          _buildSummaryCard(
            title: 'Business Category',
            content: draft.type == BuyerType.other && draft.otherTypeDescription != null
                ? 'Other: ${draft.otherTypeDescription}'
                : draft.type.displayName,
            onEdit: () => widget.onJumpToStep(0),
          ),
          const SizedBox(height: QySpacing.md),
          _buildSummaryCard(
            title: 'Business Identity',
            content: 'Name: ${draft.businessName.isNotEmpty ? draft.businessName : "Not specified"}\n'
                'Reg No: ${draft.registrationNumber ?? "None"}\n'
                'Contact: ${draft.primaryContactName ?? "Primary Account Holder"}',
            onEdit: () => widget.onJumpToStep(1),
          ),
          const SizedBox(height: QySpacing.md),
          _buildSummaryCard(
            title: 'Sourcing Location & Coverage',
            content: '${draft.lat.toStringAsFixed(4)}° N, ${draft.lng.toStringAsFixed(4)}° E\n'
                'Sourcing Radius: ${draft.sourcingRadiusKm.toInt()} km',
            onEdit: () => widget.onJumpToStep(2),
          ),
          const SizedBox(height: QySpacing.xxxl),
          QyButton(
            label: 'Confirm & Create Buyer Profile',
            isLoading: _isSubmitting,
            onPressed: _submitBuyerProfile,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String content,
    required VoidCallback onEdit,
  }) {
    return Container(
      padding: const EdgeInsets.all(QySpacing.lg),
      decoration: BoxDecoration(
        color: QyColors.neutral100,
        borderRadius: QyRadius.mdAll,
        border: Border.all(color: QyColors.neutral300),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(content, style: const TextStyle(color: QyColors.neutral700)),
              ],
            ),
          ),
          TextButton(
            onPressed: onEdit,
            child: const Text('Edit'),
          ),
        ],
      ),
    );
  }
}
