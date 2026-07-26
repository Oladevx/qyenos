// QYENOS — Core Services: App Check Service
// Loop 025: Integrates Firebase App Check (Play Integrity, DeviceCheck, reCAPTCHA v3)
// and Debug provider for local emulator testing.

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';

class AppCheckService {
  AppCheckService({FirebaseAppCheck? appCheck})
      : _appCheck = appCheck ?? FirebaseAppCheck.instance;

  final FirebaseAppCheck _appCheck;

  /// Initialize Firebase App Check per platform.
  Future<void> initialize() async {
    try {
      await _appCheck.activate(
        androidProvider: kDebugMode
            ? AndroidProvider.debug
            : AndroidProvider.playIntegrity,
        appleProvider: kDebugMode
            ? AppleProvider.debug
            : AppleProvider.deviceCheck,
        webProvider: ReCaptchaV3Provider('recaptcha-v3-site-key'),
      );
      if (kDebugMode) {
        debugPrint('🛡️ App Check activated with Debug Provider');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('⚠️ App Check activation note: $e');
      }
    }
  }
}
