// QYENOS — Profile Presentation Widgets: VerificationBadge
// Loop 065: Verification badge widget with status indicator.

import 'package:flutter/material.dart';

import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/profile/domain/entities/user_profile.dart';

class VerificationBadge extends StatelessWidget {
  const VerificationBadge({
    super.key,
    required this.status,
  });

  final VerificationStatus status;

  @override
  Widget build(BuildContext context) {
    if (status == VerificationStatus.verified) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: QyColors.primary100,
          borderRadius: QyRadius.fullAll,
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.verified, size: 14, color: QyColors.primary700),
            SizedBox(width: 4),
            Text(
              'Verified Participant',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: QyColors.primary700,
              ),
            ),
          ],
        ),
      );
    }

    if (status == VerificationStatus.pending) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: QyColors.warning,
          borderRadius: QyRadius.fullAll,
        ),
        child: const Text(
          'Verification Pending',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
