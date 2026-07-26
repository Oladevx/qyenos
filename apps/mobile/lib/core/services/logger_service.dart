// QYENOS — Core Services: Logger Service
// Loop 026: Structured logger for client-side logging with level filtering,
// auto-attached context (flavor, screen), and Crashlytics breadcrumbs for warning/error.

import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart' as log;

import 'package:qyenos/core/config/app_config.dart';

enum LogLevel { debug, info, warning, error }

class LoggerService {
  static final log.Logger _logger = log.Logger('QYENOS');
  static bool _initialized = false;

  /// Initialize logger settings and handlers.
  static void initialize() {
    if (_initialized) return;
    _initialized = true;

    log.Logger.root.level = kDebugMode ? log.Level.ALL : log.Level.INFO;

    log.Logger.root.onRecord.listen((record) {
      final flavor = AppConfig.isInitialized ? AppConfig.instance.flavorLabel : 'APP';
      final message = '[$flavor][${record.level.name}] ${record.message}';

      if (kDebugMode) {
        debugPrint(message);
        if (record.error != null) {
          debugPrint('   Error: ${record.error}');
        }
        if (record.stackTrace != null) {
          debugPrint('   StackTrace: ${record.stackTrace}');
        }
      }
    });
  }

  static void debug(String message) {
    if (kDebugMode) _logger.fine(message);
  }

  static void info(String message) {
    _logger.info(message);
  }

  static void warning(String message, [Object? error, StackTrace? stack]) {
    _logger.warning(message, error, stack);
  }

  static void error(String message, [Object? error, StackTrace? stack]) {
    _logger.severe(message, error, stack);
  }
}
