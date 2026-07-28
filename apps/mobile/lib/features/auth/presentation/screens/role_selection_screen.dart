// QYENOS — Auth Presentation Screens: RoleSelectionScreen
// Loop 036: Select primary role after authentication & route to role-specific onboarding or home.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:qyenos/core/di/app_providers.dart';
import 'package:qyenos/core/routing/app_router.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/core/widgets/qy_button.dart';
import 'package:qyenos/features/auth/domain/models/user_role.dart';
import 'package:qyenos/features/auth/presentation/widgets/qy_role_card.dart';

class RoleSelectionScreen extends ConsumerStatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  ConsumerState<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends ConsumerState<RoleSelectionScreen> {
  UserRole _selectedRole = UserRole.farmer;
  bool _isLoading = false;

  final List<UserRole> _roles = [
    UserRole.farmer,
    UserRole.buyer,
    UserRole.logistics,
    UserRole.storageOperator,
    UserRole.equipmentOwner,
    UserRole.processor,
    UserRole.financier,
    UserRole.government,
  ];

  Future<void> _submitRole() async {
    setState(() => _isLoading = true);
    await ref.read(activeRoleProvider.notifier).setRole(_selectedRole);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (_selectedRole == UserRole.farmer) {
      // Navigate to Farmer Onboarding Stepper (Phase 3)
      context.go(QyRoutes.farmCreate);
    } else if (_selectedRole == UserRole.buyer) {
      // Navigate to Buyer Onboarding Stepper (Phase 4)
      context.go(QyRoutes.buyerCreate);
    } else {
      // Direct to main dashboard for other roles
      ref.read(onboardingCompletedProvider.notifier).completeOnboarding();
      context.go(QyRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Your Role'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(QySpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(
                      'How will you use QYENOS?',
                      style: QyTextStyles.headlineMedium.copyWith(color: QyColors.primary900),
                    ),
                  ),
                  const SizedBox(height: QySpacing.xs),
                  Center(
                    child: Text(
                      'Select your primary role to customize your platform dashboard.',
                      style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: QySpacing.xl),
                itemCount: _roles.length,
                separatorBuilder: (_, __) => const SizedBox(height: QySpacing.md),
                itemBuilder: (context, index) {
                  final role = _roles[index];
                  return QyRoleCard(
                    role: role,
                    isSelected: _selectedRole == role,
                    onTap: () => setState(() => _selectedRole = role),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(QySpacing.xl),
          child: QyButton(
            label: 'Continue as ${_selectedRole.displayName.split(" ").first}',
            isLoading: _isLoading,
            onPressed: _submitRole,
          ),
        ),
      ),
    );
  }
}
