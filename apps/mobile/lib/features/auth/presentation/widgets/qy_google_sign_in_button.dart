// QYENOS — Auth Presentation Widgets: QyGoogleSignInButton
// Loop 034: Standard Google Sign-In button component.

import 'package:flutter/material.dart';

import 'package:qyenos/core/theme/design_tokens.dart';

class QyGoogleSignInButton extends StatelessWidget {
  const QyGoogleSignInButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
  });

  final VoidCallback onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: isLoading ? null : onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        padding: const EdgeInsets.symmetric(
          horizontal: QySpacing.lg,
          vertical: QySpacing.md,
        ),
        side: const BorderSide(color: QyColors.neutral300),
        shape: RoundedRectangleBorder(borderRadius: QyRadius.mdAll),
        backgroundColor: Colors.white,
      ),
      child: isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.g_mobiledata,
                  size: 28,
                  color: QyColors.primary700,
                ),
                SizedBox(width: QySpacing.sm),
                Text(
                  'Continue with Google',
                  style: TextStyle(
                    color: QyColors.neutral800,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
    );
  }
}
