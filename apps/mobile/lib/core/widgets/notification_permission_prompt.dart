// QYENOS — Shared Widgets: NotificationPermissionPrompt
// Loop 027: Soft-ask dialog explaining value proposition before OS permission prompt.

import 'package:flutter/material.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/core/widgets/qy_button.dart';

class NotificationPermissionPrompt extends StatelessWidget {
  const NotificationPermissionPrompt({
    super.key,
    required this.onAccept,
    required this.onDecline,
  });

  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: const RoundedRectangleBorder(borderRadius: QyRadius.xlAll),
      contentPadding: const EdgeInsets.all(QySpacing.xxl),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(QySpacing.lg),
            decoration: const BoxDecoration(
              color: QyColors.primary100,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_active_outlined,
              size: QyIconSize.xxl,
              color: QyColors.primary900,
            ),
          ),
          const SizedBox(height: QySpacing.xl),
          Text(
            'Stay Updated on Your Farm & Market Demands',
            style: QyTextStyles.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: QySpacing.md),
          Text(
            'Get instant alerts for buyer matches, weather warnings, and planting reminders tailored to your farm.',
            style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: QySpacing.xxl),
          QyButton(
            label: 'Enable Notifications',
            onPressed: onAccept,
          ),
          const SizedBox(height: QySpacing.md),
          QyButton(
            label: 'Maybe Later',
            variant: QyButtonVariant.ghost,
            onPressed: onDecline,
          ),
        ],
      ),
    );
  }
}
