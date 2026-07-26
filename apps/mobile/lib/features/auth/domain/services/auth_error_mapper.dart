// QYENOS — Auth Domain Services: AuthErrorMapper
// Loop 043: Consolidated Firebase Auth error code mapper.

import 'package:qyenos/core/architecture/failure.dart';

class AuthErrorMapper {
  static Failure mapErrorCode(String code, [String? customMessage]) {
    switch (code) {
      case 'invalid-phone-number':
        return const ValidationFailure('The phone number format is invalid.');
      case 'invalid-verification-code':
        return const ValidationFailure('Invalid OTP code. Please check and try again.');
      case 'session-expired':
        return const SessionExpiredFailure();
      case 'too-many-requests':
        return const ServerFailure('Too many requests. Please wait a few minutes before trying again.');
      case 'email-already-in-use':
        return const ValidationFailure('An account with this email already exists.');
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return const ValidationFailure('Invalid email or password. Please try again.');
      case 'weak-password':
        return const ValidationFailure('Password is too weak. Must be at least 6 characters.');
      case 'requires-recent-login':
        return const ValidationFailure('Please re-authenticate to perform this sensitive action.');
      case 'account-exists-with-different-credential':
        return const ValidationFailure('An account already exists with the same email using a different sign-in method.');
      default:
        return ServerFailure(customMessage ?? 'Authentication failed ($code). Please try again.');
    }
  }
}
