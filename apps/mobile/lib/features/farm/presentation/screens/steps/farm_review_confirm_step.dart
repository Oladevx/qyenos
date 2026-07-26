// QYENOS — Farm Onboarding Steps: Review & Confirm Step
// Loop 081: Final review checkpoint before Firestore persistence.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/di/app_providers.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/core/widgets/qy_button.dart';
import 'package:qyenos/features/farm/data/utils/geohash_util.dart';
import 'package:qyenos/features/farm/domain/entities/farm.dart';
import 'package:qyenos/features/farm/domain/entities/farm_type.dart';
import 'package:qyenos/features/farm/presentation/providers/farm_providers.dart';

class FarmReviewConfirmStep extends ConsumerStatefulWidget {
  const FarmReviewConfirmStep({
    super.key,
    required this.onConfirmed,
    required this.onJumpToStep,
  });

  final VoidCallback onConfirmed;
  final ValueChanged<int> onJumpToStep;

  @override
  ConsumerState<FarmReviewConfirmStep> createState() => _FarmReviewConfirmStepState();
}

class _FarmReviewConfirmStepState extends ConsumerState<FarmReviewConfirmStep> {
  bool _isSubmitting = false;

  Future<void> _createFarm() async {
    setState(() => _isSubmitting = true);
    final draft = ref.read(farmDraftProvider);

    final geohash = GeohashUtil.encode(draft.lat, draft.lng);
    final farmId = 'farm-${DateTime.now().millisecondsSinceEpoch}';

    final newFarm = Farm(
      id: farmId,
      ownerUid: 'dev-authenticated-user',
      name: draft.name,
      type: draft.type,
      lat: draft.lat,
      lng: draft.lng,
      geohash: geohash,
      sizeHectares: draft.sizeHectares,
      boundary: draft.boundary,
      createdAt: DateTime.now(),
    );

    await ref.read(farmsListProvider.notifier).addFarm(newFarm);
    ref.read(farmDraftProvider.notifier).reset();
    ref.read(onboardingCompletedProvider.notifier).state = true;

    if (!mounted) return;
    setState(() => _isSubmitting = false);
    widget.onConfirmed();
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(farmDraftProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(QySpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Review & Confirm Farm',
            style: QyTextStyles.headlineMedium.copyWith(color: QyColors.primary900),
          ),
          const SizedBox(height: QySpacing.xs),
          Text(
            'Check your farm parameters before finalizing.',
            style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
          ),
          const SizedBox(height: QySpacing.xxl),
          _buildSummaryCard(
            title: 'Farm Name & Type',
            content: '${draft.name} (${draft.type.displayName})',
            onEdit: () => widget.onJumpToStep(0),
          ),
          const SizedBox(height: QySpacing.md),
          _buildSummaryCard(
            title: 'GPS Coordinates',
            content: '${draft.lat.toStringAsFixed(4)}°N, ${draft.lng.toStringAsFixed(4)}°E',
            onEdit: () => widget.onJumpToStep(1),
          ),
          const SizedBox(height: QySpacing.md),
          _buildSummaryCard(
            title: 'Boundary & Size',
            content: '${draft.sizeHectares.toStringAsFixed(1)} Hectares (${draft.boundary.length} polygon points)',
            onEdit: () => widget.onJumpToStep(3),
          ),
          const SizedBox(height: QySpacing.xxxl),
          QyButton(
            label: 'Confirm & Create Farm',
            isLoading: _isSubmitting,
            onPressed: _createFarm,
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
