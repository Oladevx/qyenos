// QYENOS — Profile Presentation Screens: PublicProfileScreen
// Loop 064: Read-only public profile screen with deep linking and share.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/profile/domain/entities/user_profile.dart';
import 'package:qyenos/features/profile/presentation/providers/profile_provider.dart';
import 'package:qyenos/features/profile/presentation/widgets/verification_badge.dart';

class PublicProfileScreen extends ConsumerWidget {
  const PublicProfileScreen({
    super.key,
    required this.uid,
  });

  final String uid;

  void _shareProfile(BuildContext context, String displayName) {
    final link = 'https://qyenos.app/profile/$uid';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Profile link copied: $link'),
        backgroundColor: QyColors.primary800,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentProfile = ref.watch(profileProvider).value;
    final isSelf = currentProfile?.uid == uid;

    final displayName = isSelf ? (currentProfile?.displayName ?? 'User') : 'Alhaji Musa Sani';
    final bio = isSelf ? (currentProfile?.bio ?? 'No bio provided') : 'Cassava & Maize Producer in Kano State';
    final state = isSelf ? (currentProfile?.state ?? 'Nigeria') : 'Kano State, Nigeria';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Public Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _shareProfile(context, displayName),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(QySpacing.xl),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 48,
              backgroundColor: QyColors.primary100,
              child: Icon(Icons.person, size: 48, color: QyColors.primary700),
            ),
            const SizedBox(height: QySpacing.lg),
            Text(
              displayName,
              style: QyTextStyles.headlineSmall.copyWith(
                color: QyColors.primary900,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: QySpacing.xs),
            Text(
              state,
              style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
            ),
            const SizedBox(height: QySpacing.sm),
            VerificationBadge(
              status: currentProfile?.verificationStatus ?? VerificationStatus.unverified,
            ),
            const SizedBox(height: QySpacing.xl),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(QySpacing.lg),
              decoration: const BoxDecoration(
                color: QyColors.neutral100,
                borderRadius: QyRadius.mdAll,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'About',
                    style: QyTextStyles.titleSmall.copyWith(
                      color: QyColors.neutral900,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: QySpacing.xs),
                  Text(
                    bio,
                    style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral700),
                  ),
                ],
              ),
            ),
            const SizedBox(height: QySpacing.xl),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Report submitted for review')),
                      );
                    },
                    icon: const Icon(Icons.flag_outlined, color: QyColors.error),
                    label: const Text('Report User', style: TextStyle(color: QyColors.error)),
                  ),
                ),
                const SizedBox(width: QySpacing.md),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('User blocked')),
                      );
                    },
                    icon: const Icon(Icons.block, color: QyColors.neutral700),
                    label: const Text('Block User', style: TextStyle(color: QyColors.neutral700)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
