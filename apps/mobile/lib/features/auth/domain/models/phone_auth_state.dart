// QYENOS — Auth Domain: Phone Auth State
// Loop 031: State model for Phone OTP authentication.

enum PhoneAuthStatus {
  idle,
  sendingCode,
  codeSent,
  verifying,
  verified,
  error,
}

class PhoneAuthState {
  const PhoneAuthState({
    this.status = PhoneAuthStatus.idle,
    this.countryCode = '+234',
    this.phoneNumber = '',
    this.verificationId = '',
    this.resendToken,
    this.errorMessage,
  });

  final PhoneAuthStatus status;
  final String countryCode;
  final String phoneNumber;
  final String verificationId;
  final int? resendToken;
  final String? errorMessage;

  bool get isLoading =>
      status == PhoneAuthStatus.sendingCode || status == PhoneAuthStatus.verifying;

  String get fullPhoneNumber => '$countryCode$phoneNumber';

  PhoneAuthState copyWith({
    PhoneAuthStatus? status,
    String? countryCode,
    String? phoneNumber,
    String? verificationId,
    int? resendToken,
    String? errorMessage,
  }) {
    return PhoneAuthState(
      status: status ?? this.status,
      countryCode: countryCode ?? this.countryCode,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      verificationId: verificationId ?? this.verificationId,
      resendToken: resendToken ?? this.resendToken,
      errorMessage: errorMessage,
    );
  }
}
