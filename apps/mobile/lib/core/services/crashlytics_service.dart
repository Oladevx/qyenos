// QYENOS — Core Services: Crashlytics Service
// Wrapper around Firebase Crashlytics for non-fatal error recording,
// custom keys, and user identification.

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

class CrashlyticsService {
  CrashlyticsService({FirebaseCrashlytics? crashlytics})
      : _crashlytics = crashlytics ?? FirebaseCrashlytics.instance;

  final FirebaseCrashlytics _crashlytics;

  /// Record a non-fatal exception with stack trace.
  Future<void> recordError(
    dynamic exception,
    StackTrace? stack, {
    String? reason,
    bool fatal = false,
  }) async {
    try {
      if (kDebugMode) {
        debugPrint('💥 Crashlytics recorded error: $exception ($reason)');
      }
      await _crashlytics.recordError(
        exception,
        stack,
        reason: reason,
        fatal: fatal,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('⚠️ Crashlytics recording failed: $e');
      }
    }
  }

  /// Set user ID for crash reports (anonymized UID).
  Future<void> setUserId(String uid) async {
    try {
      await _crashlytics.setUserIdentifier(uid);
    } catch (_) {}
  }

  /// Set custom key-value metadata on crash reports.
  Future<void> setCustomKey(String key, Object value) async {
    try {
      await _crashlytics.setCustomKey(key, value);
    } catch (_) {}
  }
}
