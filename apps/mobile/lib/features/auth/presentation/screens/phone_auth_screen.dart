// QYENOS — Auth Presentation Screens: PhoneAuthScreen
// Loop 031: Phone number entry & OTP verification screen.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/core/widgets/qy_button.dart';
import 'package:qyenos/features/auth/domain/models/phone_auth_state.dart';
import 'package:qyenos/features/auth/presentation/providers/phone_auth_provider.dart';
import 'package:qyenos/features/auth/presentation/widgets/qy_otp_input.dart';
import 'package:qyenos/features/auth/presentation/widgets/qy_phone_input.dart';
import 'package:qyenos/features/auth/presentation/widgets/resend_code_timer.dart';

class PhoneAuthScreen extends ConsumerStatefulWidget {
  const PhoneAuthScreen({super.key});

  @override
  ConsumerState<PhoneAuthScreen> createState() => _PhoneAuthScreenState();
}

class _PhoneAuthScreenState extends ConsumerState<PhoneAuthScreen> {
  late final TextEditingController _phoneController;
  late final FocusNode _phoneFocusNode;
  String _enteredOtp = '';

  @override
  void initState() {
    super.initState();
    final initialPhone = ref.read(phoneAuthProvider).phoneNumber;
    _phoneController = TextEditingController(text: initialPhone);
    _phoneFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _phoneFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(phoneAuthProvider.select((s) => (
      status: s.status,
      countryCode: s.countryCode,
      fullPhoneNumber: s.fullPhoneNumber,
      errorMessage: s.errorMessage,
      isLoading: s.isLoading,
    )));
    final notifier = ref.read(phoneAuthProvider.notifier);

    final isOtpStep = state.status == PhoneAuthStatus.codeSent ||
        state.status == PhoneAuthStatus.verifying;

    return Scaffold(
      appBar: AppBar(
        title: Text(isOtpStep ? 'Verify Phone' : 'Sign Up / Log In'),
        leading: isOtpStep
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: notifier.resetToPhoneInput,
              )
            : null,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(QySpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: QySpacing.lg),
              Text(
                isOtpStep ? 'Enter Verification Code' : 'Welcome to QYENOS',
                style: QyTextStyles.headlineMedium.copyWith(color: QyColors.primary900),
              ),
              const SizedBox(height: QySpacing.xs),
              Text(
                isOtpStep
                    ? 'Enter the 6-digit code sent to ${state.fullPhoneNumber}'
                    : 'Enter your phone number to get started.',
                style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
              ),
              const SizedBox(height: QySpacing.xxl),

              if (state.errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(QySpacing.md),
                  decoration: const BoxDecoration(
                    color: QyColors.errorLight,
                    borderRadius: QyRadius.smAll,
                  ),
                  child: Text(
                    state.errorMessage!,
                    style: QyTextStyles.bodyMedium.copyWith(color: QyColors.error),
                  ),
                ),
                const SizedBox(height: QySpacing.lg),
              ],

              if (!isOtpStep) ...[
                // Phone input step
                QyPhoneInput(
                  controller: _phoneController,
                  focusNode: _phoneFocusNode,
                  selectedCountryCode: state.countryCode,
                  enabled: !state.isLoading,
                  onCountryChanged: notifier.updateCountryCode,
                  onPhoneNumberChanged: (_) {},  // no-op: read from controller at send-time
                ),
                const SizedBox(height: QySpacing.xxl),
                QyButton(
                  label: 'Send Verification Code',
                  isLoading: state.isLoading,
                  onPressed: () {
                    notifier.updatePhoneNumber(_phoneController.text);
                    notifier.sendOtp();
                  },
                ),
              ] else ...[
                // OTP verification step
                QyOtpInput(
                  enabled: !state.isLoading,
                  onChanged: (code) => setState(() => _enteredOtp = code),
                  onCompleted: (code) => notifier.verifyOtp(code),
                ),
                const SizedBox(height: QySpacing.xxl),
                QyButton(
                  label: 'Verify & Continue',
                  isLoading: state.isLoading,
                  onPressed: _enteredOtp.length == 6
                      ? () => notifier.verifyOtp(_enteredOtp)
                      : null,
                ),
                const SizedBox(height: QySpacing.xl),
                Center(
                  child: ResendCodeTimer(
                    onResend: () => notifier.sendOtp(),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
