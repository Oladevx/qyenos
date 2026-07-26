// QYENOS — Auth Presentation Widgets: PasswordStrengthIndicator
// Loop 033: Visual feedback for password strength.

import 'package:flutter/material.dart';

import 'package:qyenos/core/theme/design_tokens.dart';

enum PasswordStrength { weak, medium, strong }

class PasswordStrengthIndicator extends StatelessWidget {
  const PasswordStrengthIndicator({
    super.key,
    required this.password,
  });

  final String password;

  PasswordStrength get strength {
    if (password.length < 6) return PasswordStrength.weak;
    final hasLetters = password.contains(RegExp(r'[a-zA-Z]'));
    final hasDigits = password.contains(RegExp(r'[0-9]'));
    final hasSpecial = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));

    if (password.length >= 8 && hasLetters && hasDigits && hasSpecial) {
      return PasswordStrength.strong;
    }
    if (password.length >= 6 && hasLetters && hasDigits) {
      return PasswordStrength.medium;
    }
    return PasswordStrength.weak;
  }

  Color get _color => switch (strength) {
        PasswordStrength.weak => QyColors.error,
        PasswordStrength.medium => QyColors.warning,
        PasswordStrength.strong => QyColors.success,
      };

  String get _label => switch (strength) {
        PasswordStrength.weak => 'Weak password',
        PasswordStrength.medium => 'Medium password',
        PasswordStrength.strong => 'Strong password',
      };

  double get _fraction => switch (strength) {
        PasswordStrength.weak => 0.33,
        PasswordStrength.medium => 0.66,
        PasswordStrength.strong => 1.0,
      };

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: QySpacing.xs),
        LinearProgressIndicator(
          value: _fraction,
          color: _color,
          backgroundColor: QyColors.neutral200,
          minHeight: 4,
          borderRadius: QyRadius.fullAll,
        ),
        const SizedBox(height: QySpacing.xs),
        Text(
          _label,
          style: TextStyle(
            color: _color,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
