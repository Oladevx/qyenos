// QYENOS — Profile Presentation Screens: ProfileEditScreen
// Loop 058: Ongoing profile editing screen with optimistic update pattern.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/core/widgets/qy_button.dart';
import 'package:qyenos/core/widgets/qy_text_field.dart';
import 'package:qyenos/features/profile/presentation/providers/profile_provider.dart';
import 'package:qyenos/features/profile/presentation/widgets/avatar_picker.dart';

class ProfileEditScreen extends ConsumerStatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  ConsumerState<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends ConsumerState<ProfileEditScreen> {
  late TextEditingController _nameController;
  late TextEditingController _bioController;
  late TextEditingController _stateController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileProvider).value;
    _nameController = TextEditingController(text: profile?.displayName ?? '');
    _bioController = TextEditingController(text: profile?.bio ?? '');
    _stateController = TextEditingController(text: profile?.state ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _stateController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    setState(() => _isLoading = true);

    await ref.read(profileProvider.notifier).updateProfile(
          displayName: _nameController.text.trim(),
          bio: _bioController.text.trim(),
          stateName: _stateController.text.trim(),
        );

    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile updated successfully'),
        backgroundColor: QyColors.primary800,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);
    final photoUrl = profileAsync.value?.photoUrl;

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(QySpacing.xl),
          child: Column(
            children: [
              AvatarPicker(
                photoUrl: photoUrl,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Photo update options')),
                  );
                },
              ),
              const SizedBox(height: QySpacing.xxl),
              QyTextField(
                controller: _nameController,
                label: 'Display Name',
              ),
              const SizedBox(height: QySpacing.lg),
              QyTextField(
                controller: _stateController,
                label: 'State / Location',
                hintText: 'e.g. Kano',
              ),
              const SizedBox(height: QySpacing.lg),
              QyTextField(
                controller: _bioController,
                label: 'Bio',
                maxLines: 3,
              ),
              const SizedBox(height: QySpacing.xxxl),
              QyButton(
                label: 'Save Changes',
                isLoading: _isLoading,
                onPressed: _saveProfile,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
