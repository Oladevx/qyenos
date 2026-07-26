// QYENOS — Profile Presentation Screens: ProfileCreationScreen
// Loop 057: First-time profile setup screen.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/core/widgets/qy_button.dart';
import 'package:qyenos/core/widgets/qy_text_field.dart';
import 'package:qyenos/features/profile/presentation/providers/profile_provider.dart';
import 'package:qyenos/features/profile/presentation/widgets/avatar_picker.dart';

class ProfileCreationScreen extends ConsumerStatefulWidget {
  const ProfileCreationScreen({super.key, required this.onCompleted});

  final VoidCallback onCompleted;

  @override
  ConsumerState<ProfileCreationScreen> createState() => _ProfileCreationScreenState();
}

class _ProfileCreationScreenState extends ConsumerState<ProfileCreationScreen> {
  final _nameController = TextEditingController();
  final _bioController = TextEditingController();
  bool _isLoading = false;
  String? _errorText;

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _submitProfile() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _errorText = 'Display name is required');
      return;
    }

    setState(() {
      _errorText = null;
      _isLoading = true;
    });

    await ref.read(profileProvider.notifier).updateProfile(
          displayName: name,
          bio: _bioController.text.trim(),
        );

    if (!mounted) return;
    setState(() => _isLoading = false);
    widget.onCompleted();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Complete Your Profile')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(QySpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tell us about yourself',
                style: QyTextStyles.headlineMedium.copyWith(color: QyColors.primary900),
              ),
              const SizedBox(height: QySpacing.xs),
              Text(
                'Your name and photo will be displayed across the QYENOS marketplace.',
                style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
              ),
              const SizedBox(height: QySpacing.xxl),
              Center(
                child: AvatarPicker(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Photo picker will open')),
                    );
                  },
                ),
              ),
              const SizedBox(height: QySpacing.xxl),
              QyTextField(
                controller: _nameController,
                label: 'Display Name *',
                hintText: 'e.g. Ibrahim Abubakar',
                errorText: _errorText,
              ),
              const SizedBox(height: QySpacing.lg),
              QyTextField(
                controller: _bioController,
                label: 'Bio / Short Summary (Optional)',
                hintText: 'e.g. Commercial Maize Farmer in Kaduna with 50 hectares.',
                maxLines: 3,
              ),
              const SizedBox(height: QySpacing.xxxl),
              QyButton(
                label: 'Save & Continue',
                isLoading: _isLoading,
                onPressed: _submitProfile,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
