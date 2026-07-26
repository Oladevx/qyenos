// QYENOS — Profile Presentation Widgets: ProfileCompletenessCard
// Loop 063: Profile completeness ring and interactive progress card.

import 'package:flutter/material.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/profile/domain/entities/user_profile.dart';

class ProfileCompletenessCalculator {
  static double calculate(UserProfile? profile) {
    if (profile == null) return 0.0;
    int score = 0;
    if (profile.displayName != null && profile.displayName!.isNotEmpty) score += 30;
    if (profile.photoUrl != null && profile.photoUrl!.isNotEmpty) score += 30;
    if (profile.bio != null && profile.bio!.isNotEmpty) score += 20;
    if (profile.isVerified) score += 20;
    return score / 100.0;
  }

  static String getNextTask(UserProfile? profile) {
    if (profile == null) return 'Set your display name';
    if (profile.displayName == null || profile.displayName!.isEmpty) return 'Add display name';
    if (profile.photoUrl == null || profile.photoUrl!.isEmpty) return 'Add profile photo';
    if (profile.bio == null || profile.bio!.isEmpty) return 'Add a short bio';
    if (!profile.isVerified) return 'Verify your identity';
    return 'Profile 100% complete!';
  }
}

class ProfileCompletenessCard extends StatelessWidget {
  const ProfileCompletenessCard({
    super.key,
    required this.profile,
    required this.onTapCta,
  });

  final UserProfile? profile;
  final VoidCallback onTapCta;

  @override
  Widget build(BuildContext context) {
    final completeness = ProfileCompletenessCalculator.calculate(profile);
    final percentInt = (completeness * 100).toInt();
    final nextTask = ProfileCompletenessCalculator.getNextTask(profile);

    return Container(
      padding: const EdgeInsets.all(QySpacing.lg),
      decoration: BoxDecoration(
        color: QyColors.primary50,
        borderRadius: QyRadius.lgAll,
        border: Border.all(color: QyColors.primary200),
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 54,
                height: 54,
                child: CircularProgressIndicator(
                  value: completeness,
                  strokeWidth: 5,
                  backgroundColor: QyColors.primary200,
                  color: QyColors.primary700,
                ),
              ),
              Text(
                '$percentInt%',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: QyColors.primary900,
                ),
              ),
            ],
          ),
          const SizedBox(width: QySpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Profile Completeness',
                  style: QyTextStyles.titleSmall.copyWith(
                    color: QyColors.primary900,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: QySpacing.xs),
                Text(
                  nextTask,
                  style: QyTextStyles.bodySmall.copyWith(color: QyColors.neutral700),
                ),
              ],
            ),
          ),
          if (percentInt < 100)
            TextButton(
              onPressed: onTapCta,
              child: const Text('Complete'),
            ),
        ],
      ),
    );
  }
}
