// QYENOS — Auth Presentation Screens: AccountRecoveryScreen
// Loop 054: Support form for locked-out users.

import 'package:flutter/material.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/core/widgets/qy_button.dart';
import 'package:qyenos/core/widgets/qy_text_field.dart';

class AccountRecoveryScreen extends StatefulWidget {
  const AccountRecoveryScreen({super.key});

  @override
  State<AccountRecoveryScreen> createState() => _AccountRecoveryScreenState();
}

class _AccountRecoveryScreenState extends State<AccountRecoveryScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _detailsController = TextEditingController();
  bool _isLoading = false;
  bool _submitted = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _detailsController.dispose();
    super.dispose();
  }

  Future<void> _submitRequest() async {
    final details = _detailsController.text.trim();
    if (details.isEmpty) return;

    setState(() => _isLoading = true);
    await Future<void>.delayed(const Duration(milliseconds: 600));

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _submitted = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Account Recovery')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(QySpacing.xl),
          child: _submitted ? _buildConfirmation() : _buildForm(),
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Can\'t access your account?',
          style: QyTextStyles.headlineMedium.copyWith(color: QyColors.primary900),
        ),
        const SizedBox(height: QySpacing.xs),
        Text(
          'Provide your details below and our human support team will verify and assist you.',
          style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
        ),
        const SizedBox(height: QySpacing.xl),
        QyTextField(
          controller: _nameController,
          label: 'Your Full Name',
          hintText: 'John Doe',
        ),
        const SizedBox(height: QySpacing.md),
        QyTextField(
          controller: _phoneController,
          label: 'Old / Registered Phone Number',
          hintText: '+234 803 000 0000',
        ),
        const SizedBox(height: QySpacing.md),
        QyTextField(
          controller: _detailsController,
          label: 'Description of the issue',
          hintText: 'Explain why you cannot access your phone/email...',
          maxLines: 4,
        ),
        const SizedBox(height: QySpacing.xxl),
        QyButton(
          label: 'Submit Recovery Request',
          isLoading: _isLoading,
          onPressed: _submitRequest,
        ),
      ],
    );
  }

  Widget _buildConfirmation() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: QySpacing.xxl),
        const Icon(Icons.verified_user, size: 64, color: QyColors.primary700),
        const SizedBox(height: QySpacing.lg),
        Text(
          'Request Received',
          style: QyTextStyles.headlineSmall.copyWith(color: QyColors.primary900),
        ),
        const SizedBox(height: QySpacing.sm),
        Text(
          'Our support team will review your details and reach out to verify your identity within 24 hours.',
          textAlign: TextAlign.center,
          style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
        ),
        const SizedBox(height: QySpacing.xxl),
        QyButton(
          label: 'Back to Sign In',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
