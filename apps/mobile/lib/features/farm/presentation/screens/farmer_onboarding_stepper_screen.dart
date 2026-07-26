// QYENOS — Farm Presentation Screens: FarmerOnboardingStepperScreen
// Loop 076 & 091: Stepper shell managing step state, progress indicator, and skip/complete-later exit.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/farm/presentation/providers/farm_providers.dart';
import 'package:qyenos/features/farm/presentation/screens/steps/farm_boundary_step.dart';
import 'package:qyenos/features/farm/presentation/screens/steps/farm_location_step.dart';
import 'package:qyenos/features/farm/presentation/screens/steps/farm_name_type_step.dart';
import 'package:qyenos/features/farm/presentation/screens/steps/farm_review_confirm_step.dart';
import 'package:qyenos/features/farm/presentation/screens/steps/farm_size_step.dart';

class FarmerOnboardingStepperScreen extends ConsumerWidget {
  const FarmerOnboardingStepperScreen({super.key, required this.onCompleted});

  final VoidCallback onCompleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentStep = ref.watch(stepperStepProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Step ${currentStep + 1} of 5'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: LinearProgressIndicator(
            value: (currentStep + 1) / 5,
            backgroundColor: QyColors.primary100,
            valueColor: const AlwaysStoppedAnimation<Color>(QyColors.primary700),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              // Loop 091: Skip for now exit point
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
            FarmNameTypeStep(
              onNext: () => ref.read(stepperStepProvider.notifier).state = 1,
            ),
            FarmLocationStep(
              onNext: () => ref.read(stepperStepProvider.notifier).state = 2,
              onBack: () => ref.read(stepperStepProvider.notifier).state = 0,
            ),
            FarmBoundaryStep(
              onNext: () => ref.read(stepperStepProvider.notifier).state = 3,
              onBack: () => ref.read(stepperStepProvider.notifier).state = 1,
            ),
            FarmSizeStep(
              onNext: () => ref.read(stepperStepProvider.notifier).state = 4,
              onBack: () => ref.read(stepperStepProvider.notifier).state = 2,
            ),
            FarmReviewConfirmStep(
              onJumpToStep: (step) => ref.read(stepperStepProvider.notifier).state = step,
              onConfirmed: onCompleted,
            ),
          ],
        ),
      ),
    );
  }
}
