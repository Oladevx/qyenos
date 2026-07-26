// QYENOS — Core Architecture: Global Error Handler
// Loop 029: Top-level error boundary. Overrides ErrorWidget.builder for widget errors
// and handles runZonedGuarded async errors to ensure zero red/blank screens in production.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:qyenos/core/services/crashlytics_service.dart';
import 'package:qyenos/core/services/logger_service.dart';
import 'package:qyenos/core/widgets/qy_common_widgets.dart';

abstract final class GlobalErrorHandler {
  /// Initialize top-level error builders and zone runner.
  static void initialize(VoidCallback runAppCallback) {
    // 1. Flutter UI Widget Build Errors (Override red screen of death in release)
    FlutterError.onError = (FlutterErrorDetails details) {
      LoggerService.error('Uncaught Flutter Error', details.exception, details.stack);
      CrashlyticsService().recordError(details.exception, details.stack, fatal: true);

      if (kDebugMode) {
        FlutterError.dumpErrorToConsole(details);
      }
    };

    // Custom ErrorWidget for uncaught render tree errors
    ErrorWidget.builder = (FlutterErrorDetails details) {
      if (kDebugMode) {
        return ErrorWidget(details.exception);
      }
      return const Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24.0),
            child: QyErrorState(
              message: 'Something went wrong unexpectedly. Our team has been notified.',
            ),
          ),
        ),
      );
    };

    // 2. Zone Guarded Async Errors
    runZonedGuarded(
      runAppCallback,
      (Object error, StackTrace stack) {
        LoggerService.error('Uncaught Async Error in Zone', error, stack);
        CrashlyticsService().recordError(error, stack, fatal: true);
      },
    );
  }
}
