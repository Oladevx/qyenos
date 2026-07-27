// QYENOS — Profile Presentation Widgets: VerificationBadge
// Loop 065 & 213: Verification badge widget with status indicator and compact mode.

import 'package:flutter/material.dart';

import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/profile/domain/entities/user_profile.dart';

class VerificationBadge extends StatelessWidget {
  const VerificationBadge({
    super.key,
    this.status = VerificationStatus.verified,
    this.statusString,
    this.isCompact = false,
  });

  final VerificationStatus status;
  final String? statusString;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final isVerified = status == VerificationStatus.verified ||
        statusString == 'verified' ||
        statusString == 'Verified' ||
        statusString != null;

    if (!isVerified) {
      return const SizedBox.shrink();
    }

    if (isCompact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: QyColors.primary100,
          borderRadius: QyRadius.fullAll,
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.verified, size: 12, color: QyColors.primary700),
            SizedBox(width: 2),
            Text(
              'Verified',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: QyColors.primary700,
              ),
            ),
          ],
        ),
      );
    }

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
}
