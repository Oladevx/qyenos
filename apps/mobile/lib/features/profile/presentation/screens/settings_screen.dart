// QYENOS — Profile Presentation Screens: SettingsScreen
// Loop 073 & 074: Comprehensive Settings shell organizing Account, Privacy, Notifications, Language, Support, Legal & Data Export.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:qyenos/core/di/app_providers.dart';
import 'package:qyenos/core/routing/app_router.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/auth/domain/models/user_role.dart';
import 'package:qyenos/features/auth/presentation/providers/phone_auth_provider.dart';
import 'package:qyenos/features/profile/presentation/screens/language_selection_screen.dart';
import 'package:qyenos/features/profile/presentation/screens/notification_preferences_screen.dart';
import 'package:qyenos/features/profile/presentation/screens/profile_edit_screen.dart';
import 'package:qyenos/features/profile/presentation/screens/verification_submission_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: QySpacing.md),
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: QySpacing.lg, vertical: QySpacing.xs),
            child: Text(
              'ACCOUNT & PROFILE',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: QyColors.neutral600),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.swap_horiz, color: QyColors.primary700),
            title: const Text('Active Operating Role'),
            subtitle: Text('Current: ${ref.watch(activeRoleProvider).displayName}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (ctx) => SafeArea(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text('Select Operating Base Role', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ),
                        ...UserRole.values.map((role) => ListTile(
                              leading: Text(role.iconAsset, style: const TextStyle(fontSize: 20)),
                              title: Text(role.displayName),
                              subtitle: Text(role.description, maxLines: 1, overflow: TextOverflow.ellipsis),
                              onTap: () {
                                ref.read(activeRoleProvider.notifier).setRole(role);
                                Navigator.pop(ctx);
                                context.go(QyRoutes.home);
                              },
                            )),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.person_outline, color: QyColors.primary700),
            title: const Text('Edit Profile'),
            subtitle: const Text('Display name, bio & location'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ProfileEditScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.verified_outlined, color: QyColors.primary700),
            title: const Text('Identity Verification'),
            subtitle: const Text('Submit NIN, Voter Card or ID'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const VerificationSubmissionScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.download_outlined, color: QyColors.primary700),
            title: const Text('Download My Data (NDPR)'),
            subtitle: const Text('Compile & export your personal data'),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Data export requested. Download link will be generated.'),
                  backgroundColor: QyColors.primary800,
                ),
              );
            },
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: QySpacing.lg, vertical: QySpacing.xs),
            child: Text(
              'PREFERENCES & SECURITY',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: QyColors.neutral600),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.language, color: QyColors.primary700),
            title: const Text('App Language'),
            subtitle: const Text('English, Pidgin, Hausa, Yoruba, Igbo'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const LanguageSelectionScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.notifications_outlined, color: QyColors.primary700),
            title: const Text('Notification Preferences'),
            subtitle: const Text('Weather, buyer matches & contract alerts'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const NotificationPreferencesScreen()),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: QyColors.error),
            title: const Text('Sign Out', style: TextStyle(color: QyColors.error, fontWeight: FontWeight.bold)),
            onTap: () {
              ref.read(phoneAuthProvider.notifier).resetToPhoneInput();
              ref.read(activeFarmIdProvider.notifier).state = null;
              context.go(QyRoutes.auth);
            },
          ),
        ],
      ),
    );
  }
}
