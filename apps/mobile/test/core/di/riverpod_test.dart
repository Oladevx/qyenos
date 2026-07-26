// QYENOS — Loop 006 Unit Tests: Riverpod Container & App Providers
// Verifies reading providers via ProviderContainer.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:qyenos/core/di/app_providers.dart';

void main() {
  group('App-scoped Riverpod Providers', () {
    test('themeModeProvider defaults to ThemeMode.system', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final themeMode = container.read(themeModeProvider);
      expect(themeMode, ThemeMode.system);
    });

    test('localeProvider defaults to English (en)', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final locale = container.read(localeProvider);
      expect(locale, const Locale('en'));
    });

    test('activeFarmIdProvider defaults to null', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final farmId = container.read(activeFarmIdProvider);
      expect(farmId, isNull);
    });

    test('isOnlineProvider defaults to true', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final isOnline = container.read(isOnlineProvider);
      expect(isOnline, isTrue);
    });

    test('themeModeProvider value can be updated', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(themeModeProvider.notifier).state = ThemeMode.dark;
      expect(container.read(themeModeProvider), ThemeMode.dark);
    });
  });
}
