// QYENOS — App Root Widget
// Wires ThemeData, GoRouter, l10n, Riverpod scope, and FlavorBanner.

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/config/app_config.dart';
import 'package:qyenos/core/di/app_providers.dart';
import 'package:qyenos/core/routing/app_router.dart';
import 'package:qyenos/core/theme/app_theme.dart';
import 'package:qyenos/core/widgets/flavor_banner.dart';

class QyenosApp extends ConsumerWidget {
  const QyenosApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);

    return MaterialApp.router(
      title: AppConfig.isInitialized ? AppConfig.instance.appName : 'Qyenos',
      debugShowCheckedModeBanner: false,

      // ── Theme ───────────────────────────────────────────────
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,

      // ── Routing ─────────────────────────────────────────────
      routerConfig: router,

      // ── Builder (Flavor Banner overlay inside Directionality context) ──
      builder: (context, child) {
        return FlavorBanner(
          child: child ?? const SizedBox.shrink(),
        );
      },

      // ── Localization ────────────────────────────────────────
      locale: locale,
      supportedLocales: const [
        Locale('en'), // English
        Locale('pcm'), // Nigerian Pidgin
        Locale('ha'), // Hausa
        Locale('yo'), // Yoruba
        Locale('ig'), // Igbo
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
