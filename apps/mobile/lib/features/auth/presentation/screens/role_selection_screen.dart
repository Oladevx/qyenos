// QYENOS — Auth Presentation Screens: RoleSelectionScreen
// Loop 036: Select primary role after authentication.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
    await Future<void>.delayed(const Duration(milliseconds: 600));

    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Selected role: ${_selectedRole.displayName}'),
        backgroundColor: QyColors.primary800,
      ),
    );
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
                  Text(
                    'How will you use QYENOS?',
                    style: QyTextStyles.headlineMedium.copyWith(color: QyColors.primary900),
                  ),
                  const SizedBox(height: QySpacing.xs),
                  Text(
                    'Select your primary role to customize your platform dashboard.',
                    style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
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
            Padding(
              padding: const EdgeInsets.all(QySpacing.xl),
              child: QyButton(
                label: 'Continue as ${_selectedRole.displayName.split(" ").first}',
                isLoading: _isLoading,
                onPressed: _submitRole,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
