// QYENOS — Auth Presentation Screens: ForgotPasswordScreen
// Loop 045: Account-enumeration-safe password reset flow.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/core/widgets/qy_button.dart';
import 'package:qyenos/core/widgets/qy_text_field.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  bool _isLoading = false;
  bool _submitted = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendResetLink() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) return;

    setState(() => _isLoading = true);
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
    } catch (_) {
      // Enumeration-safe: swallow errors so non-existent emails return identical response
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _submitted = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reset Password')),
      body: SafeArea(
        child: Padding(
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
          'Forgot your password?',
          style: QyTextStyles.headlineMedium.copyWith(color: QyColors.primary900),
        ),
        const SizedBox(height: QySpacing.xs),
        Text(
          'Enter your account email address and we will send you a reset link.',
          style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
        ),
        const SizedBox(height: QySpacing.xl),
        QyTextField(
          controller: _emailController,
          label: 'Email Address',
          hintText: 'name@company.com',
          keyboardType: TextInputType.emailAddress,
        ),
        const Spacer(),
        QyButton(
          label: 'Send Reset Link',
          isLoading: _isLoading,
          onPressed: _sendResetLink,
        ),
      ],
    );
  }

  Widget _buildConfirmation() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.mark_email_read, size: 64, color: QyColors.primary700),
        const SizedBox(height: QySpacing.lg),
        Text(
          'Check Your Email',
          style: QyTextStyles.headlineSmall.copyWith(color: QyColors.primary900),
        ),
        const SizedBox(height: QySpacing.sm),
        Text(
          'If an account exists for ${_emailController.text}, a password reset link has been sent.',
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
