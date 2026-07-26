// QYENOS — Auth Presentation: Phone Auth Provider
// Loop 031: Riverpod StateNotifier managing Firebase Phone Auth OTP flow.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/services/analytics_service.dart';
import 'package:qyenos/features/auth/domain/models/phone_auth_state.dart';

final phoneAuthProvider =
    StateNotifierProvider<PhoneAuthNotifier, PhoneAuthState>((ref) {
  return PhoneAuthNotifier(ref);
});

class PhoneAuthNotifier extends StateNotifier<PhoneAuthState> {
  PhoneAuthNotifier(this.ref, {FirebaseAuth? auth, AnalyticsService? analytics})
      : _auth = auth ?? FirebaseAuth.instance,
        _analytics = analytics ?? AnalyticsService(),
        super(const PhoneAuthState());

  final Ref ref;
  final FirebaseAuth _auth;
  final AnalyticsService _analytics;

  void updateCountryCode(String code) {
    state = state.copyWith(countryCode: code);
  }

  void updatePhoneNumber(String number) {
    state = state.copyWith(phoneNumber: number);
  }

  /// Sends 6-digit OTP code to the entered phone number.
  Future<void> sendOtp() async {
    final fullNumber = state.fullPhoneNumber.trim();

    if (state.phoneNumber.trim().length < 7) {
      state = state.copyWith(
        status: PhoneAuthStatus.error,
        errorMessage: 'Please enter a valid phone number',
      );
      return;
    }

    state = state.copyWith(status: PhoneAuthStatus.sendingCode, errorMessage: null);

    try {
      if (kIsWeb) {
        // Web confirmation result flow
        final confirmationResult = await _auth.signInWithPhoneNumber(fullNumber);
        state = state.copyWith(
          status: PhoneAuthStatus.codeSent,
          verificationId: confirmationResult.verificationId,
        );
        await _analytics.logEvent(AnalyticsEvent.otpRequested);
      } else {
        // Native Android/iOS Phone Auth flow
        await _auth.verifyPhoneNumber(
          phoneNumber: fullNumber,
          forceResendingToken: state.resendToken,
          verificationCompleted: (PhoneAuthCredential credential) async {
            // Auto-retrieval / instant verification on Android
            await _signInWithCredential(credential);
          },
          verificationFailed: (FirebaseAuthException e) {
            final friendlyMsg = _mapAuthError(e.code);
            state = state.copyWith(
              status: PhoneAuthStatus.error,
              errorMessage: friendlyMsg,
            );
          },
          codeSent: (String verificationId, int? resendToken) {
            state = state.copyWith(
              status: PhoneAuthStatus.codeSent,
              verificationId: verificationId,
              resendToken: resendToken,
            );
            _analytics.logEvent(AnalyticsEvent.otpRequested);
          },
          codeAutoRetrievalTimeout: (String verificationId) {
            state = state.copyWith(verificationId: verificationId);
          },
        );
      }
    } catch (e) {
      state = state.copyWith(
        status: PhoneAuthStatus.error,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  /// Verifies the entered 6-digit OTP code.
  Future<void> verifyOtp(String smsCode) async {
    if (smsCode.length != 6) {
      state = state.copyWith(
        status: PhoneAuthStatus.error,
        errorMessage: 'OTP code must be 6 digits',
      );
      return;
    }

    state = state.copyWith(status: PhoneAuthStatus.verifying, errorMessage: null);

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: state.verificationId,
        smsCode: smsCode,
      );
      await _signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(
        status: PhoneAuthStatus.error,
        errorMessage: _mapAuthError(e.code),
      );
    } catch (e) {
      state = state.copyWith(
        status: PhoneAuthStatus.error,
        errorMessage: 'Invalid OTP code. Please check and try again.',
      );
    }
  }

  Future<void> _signInWithCredential(AuthCredential credential) async {
    final userCredential = await _auth.signInWithCredential(credential);
    if (userCredential.user != null) {
      state = state.copyWith(status: PhoneAuthStatus.verified);
      await _analytics.logEvent(AnalyticsEvent.otpVerified);
    }
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'invalid-phone-number':
        return 'The phone number format is invalid.';
      case 'invalid-verification-code':
        return 'Invalid OTP code. Please enter the code sent to your phone.';
      case 'session-expired':
        return 'OTP session expired. Please tap resend code.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a few minutes before trying again.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }

  void resetToPhoneInput() {
    state = state.copyWith(
      status: PhoneAuthStatus.idle,
      errorMessage: null,
    );
  }
}
