// QYENOS — Core Services: Performance Monitoring Service
// Wraps Firebase Performance Traces with automatic try/finally safety.

import 'package:firebase_performance/firebase_performance.dart';
import 'package:flutter/foundation.dart';

class PerformanceService {
  /// Trace wrapper — executes [action] while recording a named performance trace.
  /// Automatically stops trace in a `finally` block to prevent trace leakage.
  /// Trace-wrapping initialization failures never suppress the underlying action execution.
  static Future<T> trace<T>(
    String traceName,
    Future<T> Function() action, {
    Map<String, String>? attributes,
  }) async {
    Trace? trace;

    try {
      try {
        trace = FirebasePerformance.instance.newTrace(traceName);
        if (attributes != null) {
          attributes.forEach((key, value) {
            trace?.putAttribute(key, value);
          });
        }
        await trace.start();
        if (kDebugMode) {
          debugPrint('⏱️ Trace started: $traceName');
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint('⚠️ Trace start skipped (uninitialized or test environment): $e');
        }
      }

      return await action();
    } finally {
      try {
        await trace?.stop();
        if (kDebugMode) {
          debugPrint('⏱️ Trace stopped: $traceName');
        }
      } catch (_) {}
    }
  }

  /// Measure cold start time against the 2-second budget.
  static Future<void> recordColdStart(Duration startupDuration) async {
    if (startupDuration.inMilliseconds > 2000 && kDebugMode) {
      debugPrint('⚠️ Cold start exceeded 2s budget: ${startupDuration.inMilliseconds}ms');
    }
    await trace(
      'cold_start_time',
      () async {},
      attributes: {
        'duration_ms': startupDuration.inMilliseconds.toString(),
      },
    );
  }
}
