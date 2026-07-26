// QYENOS — Buyer Presentation Screens: BuyerOnboardingStepperScreen
// Loop 101: Buyer onboarding stepper shell managing step state, progress bar, and draft persistence.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/buyer/presentation/providers/buyer_providers.dart';
import 'package:qyenos/features/buyer/presentation/screens/steps/buyer_business_profile_step.dart';
import 'package:qyenos/features/buyer/presentation/screens/steps/buyer_location_step.dart';
import 'package:qyenos/features/buyer/presentation/screens/steps/buyer_review_confirm_step.dart';
import 'package:qyenos/features/buyer/presentation/screens/steps/buyer_type_step.dart';

class BuyerOnboardingStepperScreen extends ConsumerWidget {
  const BuyerOnboardingStepperScreen({
    super.key,
    required this.onCompleted,
  });

  final VoidCallback onCompleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentStep = ref.watch(buyerStepperStepProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Buyer Onboarding • Step ${currentStep + 1} of 4'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: LinearProgressIndicator(
            value: (currentStep + 1) / 4,
            backgroundColor: QyColors.primary100,
            valueColor: const AlwaysStoppedAnimation<Color>(QyColors.primary700),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              // Complete later / skip exit
              onCompleted();
            },
            child: const Text('Do This Later'),
          ),
        ],
      ),
      body: SafeArea(
        child: IndexedStack(
          index: currentStep,
          children: [
            BuyerTypeStep(
              onNext: () => ref.read(buyerStepperStepProvider.notifier).state = 1,
            ),
            BuyerBusinessProfileStep(
              onNext: () => ref.read(buyerStepperStepProvider.notifier).state = 2,
              onBack: () => ref.read(buyerStepperStepProvider.notifier).state = 0,
            ),
            BuyerLocationStep(
              onNext: () => ref.read(buyerStepperStepProvider.notifier).state = 3,
              onBack: () => ref.read(buyerStepperStepProvider.notifier).state = 1,
            ),
            BuyerReviewConfirmStep(
              onJumpToStep: (step) => ref.read(buyerStepperStepProvider.notifier).state = step,
              onConfirmed: onCompleted,
            ),
          ],
        ),
      ),
    );
  }
}
