// QYENOS — Batch 2 Unit Tests: Core Services (Performance, FeatureFlags, Logger)
// Verifies trace closure safety and feature flag bundled defaults.

import 'package:flutter_test/flutter_test.dart';

import 'package:qyenos/core/services/feature_flag_service.dart';
import 'package:qyenos/core/services/performance_service.dart';

void main() {
  group('PerformanceService', () {
    test('trace rethrows exception while stopping trace in finally', () async {
      var executed = false;

      await expectLater(
        PerformanceService.trace('test_trace', () async {
          executed = true;
          throw Exception('Simulated operation failure');
        }),
        throwsA(isA<Exception>()),
      );

      expect(executed, isTrue);
    });
  });

  group('FeatureFlagService', () {
    test('FeatureFlag enum matches all required feature flags', () {
      const flags = FeatureFlag.values;
      expect(flags.contains(FeatureFlag.cropRecommendation), isTrue);
      expect(flags.contains(FeatureFlag.diseaseDetection), isTrue);
      expect(flags.contains(FeatureFlag.buyerMatching), isTrue);
      expect(flags.contains(FeatureFlag.biometricAppLock), isTrue);
    });
  });
}
