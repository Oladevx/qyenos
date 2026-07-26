// QYENOS — Design System: App Theme
// Material 3 ThemeData — light and dark variants.
// Builds from design tokens — no hardcoded values.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';


import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';

abstract final class AppTheme {
  static ThemeData get light => _buildTheme(isDark: false);
  static ThemeData get dark => _buildTheme(isDark: true);

  static ThemeData _buildTheme({required bool isDark}) {
    final colorScheme = isDark ? _darkColorScheme : _lightColorScheme;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      brightness: isDark ? Brightness.dark : Brightness.light,

      // ── Typography ───────────────────────────────────────────
      textTheme: TextTheme(
        displayLarge: QyTextStyles.displayLarge,
        displayMedium: QyTextStyles.displayMedium,
        displaySmall: QyTextStyles.displaySmall,
        headlineLarge: QyTextStyles.headlineLarge,
        headlineMedium: QyTextStyles.headlineMedium,
        headlineSmall: QyTextStyles.headlineSmall,
        titleLarge: QyTextStyles.titleLarge,
        titleMedium: QyTextStyles.titleMedium,
        titleSmall: QyTextStyles.titleSmall,
        bodyLarge: QyTextStyles.bodyLarge,
        bodyMedium: QyTextStyles.bodyMedium,
        bodySmall: QyTextStyles.bodySmall,
        labelLarge: QyTextStyles.labelLarge,
        labelMedium: QyTextStyles.labelMedium,
        labelSmall: QyTextStyles.labelSmall,
      ),

      // ── Scaffold & Background ─────────────────────────────────
      scaffoldBackgroundColor: isDark ? QyColors.backgroundDark : QyColors.surfaceLight,

      // ── AppBar ────────────────────────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? QyColors.surfaceDark : QyColors.surfaceLight,
        foregroundColor: isDark ? Colors.white : QyColors.neutral900,
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: QyTextStyles.titleLarge.copyWith(
          color: isDark ? Colors.white : QyColors.neutral900,
        ),
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),

      // ── Card ──────────────────────────────────────────────────
      cardTheme: CardThemeData(
        color: isDark ? QyColors.cardDark : QyColors.cardLight,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: QyRadius.lgAll),
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.zero,
      ),

      // ── Elevated Button ───────────────────────────────────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: QyColors.primary900,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: QySpacing.xxl,
            vertical: QySpacing.lg,
          ),
          shape: const RoundedRectangleBorder(borderRadius: QyRadius.lgAll),
          textStyle: QyTextStyles.labelLarge.copyWith(fontSize: 15),
          minimumSize: const Size(double.infinity, 52),
        ),
      ),

      // ── Outlined Button ───────────────────────────────────────
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: QyColors.primary900,
          side: const BorderSide(color: QyColors.primary900, width: 1.5),
          padding: const EdgeInsets.symmetric(
            horizontal: QySpacing.xxl,
            vertical: QySpacing.lg,
          ),
          shape: const RoundedRectangleBorder(borderRadius: QyRadius.lgAll),
          textStyle: QyTextStyles.labelLarge.copyWith(fontSize: 15),
          minimumSize: const Size(double.infinity, 52),
        ),
      ),

      // ── Text Button ───────────────────────────────────────────
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: QyColors.primary700,
          textStyle: QyTextStyles.labelLarge,
          padding: const EdgeInsets.symmetric(
            horizontal: QySpacing.md,
            vertical: QySpacing.sm,
          ),
        ),
      ),

      // ── Input Fields ──────────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? QyColors.neutral800 : QyColors.neutral50,
        border: OutlineInputBorder(
          borderRadius: QyRadius.lgAll,
          borderSide: BorderSide(
            color: isDark ? QyColors.neutral700 : QyColors.neutral200,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: QyRadius.lgAll,
          borderSide: BorderSide(
            color: isDark ? QyColors.neutral700 : QyColors.neutral200,
          ),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: QyRadius.lgAll,
          borderSide: BorderSide(color: QyColors.primary700, width: 2),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: QyRadius.lgAll,
          borderSide: BorderSide(color: QyColors.error),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: QySpacing.lg,
          vertical: QySpacing.lg,
        ),
        labelStyle: QyTextStyles.bodyMedium.copyWith(
          color: isDark ? QyColors.neutral400 : QyColors.neutral600,
        ),
        hintStyle: QyTextStyles.bodyMedium.copyWith(
          color: isDark ? QyColors.neutral500 : QyColors.neutral400,
        ),
      ),

      // ── Bottom Navigation ─────────────────────────────────────
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? QyColors.surfaceDark : Colors.white,
        indicatorColor: QyColors.primary100,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return QyTextStyles.labelSmall.copyWith(color: QyColors.primary900);
          }
          return QyTextStyles.labelSmall.copyWith(color: QyColors.neutral500);
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: QyColors.primary900);
          }
          return const IconThemeData(color: QyColors.neutral500);
        }),
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
      ),

      // ── Chip ─────────────────────────────────────────────────
      chipTheme: ChipThemeData(
        backgroundColor: isDark ? QyColors.neutral800 : QyColors.neutral100,
        selectedColor: QyColors.primary100,
        labelStyle: QyTextStyles.labelMedium,
        padding: const EdgeInsets.symmetric(
          horizontal: QySpacing.md,
          vertical: QySpacing.xs,
        ),
        shape: const RoundedRectangleBorder(borderRadius: QyRadius.fullAll),
        side: BorderSide.none,
      ),

      // ── Divider ───────────────────────────────────────────────
      dividerTheme: DividerThemeData(
        color: isDark ? QyColors.neutral800 : QyColors.neutral100,
        thickness: 1,
        space: 1,
      ),

      // ── FAB ──────────────────────────────────────────────────
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: QyColors.accent700,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: QyRadius.lgAll),
      ),

      // ── Snackbar ─────────────────────────────────────────────
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? QyColors.neutral100 : QyColors.neutral900,
        contentTextStyle: QyTextStyles.bodyMedium.copyWith(
          color: isDark ? QyColors.neutral900 : Colors.white,
        ),
        shape: const RoundedRectangleBorder(borderRadius: QyRadius.lgAll),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ── Color Schemes ──────────────────────────────────────────────

  static const ColorScheme _lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: QyColors.primary900,
    onPrimary: Colors.white,
    primaryContainer: QyColors.primary100,
    onPrimaryContainer: QyColors.primary900,
    secondary: QyColors.accent700,
    onSecondary: Colors.white,
    secondaryContainer: QyColors.accent100,
    onSecondaryContainer: QyColors.accent900,
    tertiary: QyColors.info,
    onTertiary: Colors.white,
    tertiaryContainer: QyColors.infoLight,
    onTertiaryContainer: QyColors.info,
    error: QyColors.error,
    onError: Colors.white,
    errorContainer: QyColors.errorLight,
    onErrorContainer: QyColors.error,
    surface: QyColors.surfaceLight,
    onSurface: QyColors.neutral900,
    surfaceContainerHighest: QyColors.neutral100,
    onSurfaceVariant: QyColors.neutral700,
    outline: QyColors.neutral300,
    outlineVariant: QyColors.neutral200,
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: QyColors.neutral900,
    onInverseSurface: QyColors.neutral50,
    inversePrimary: QyColors.primary300,
  );

  static const ColorScheme _darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: QyColors.primary300,
    onPrimary: QyColors.primaryDark,
    primaryContainer: QyColors.primary800,
    onPrimaryContainer: QyColors.primary100,
    secondary: QyColors.accent400,
    onSecondary: QyColors.neutral900,
    secondaryContainer: QyColors.accent800,
    onSecondaryContainer: QyColors.accent100,
    tertiary: Color(0xFF90CAF9),
    onTertiary: Color(0xFF0D47A1),
    tertiaryContainer: QyColors.info,
    onTertiaryContainer: QyColors.infoLight,
    error: Color(0xFFEF9A9A),
    onError: Color(0xFF7F0000),
    errorContainer: Color(0xFFC62828),
    onErrorContainer: Color(0xFFFFEBEE),
    surface: QyColors.surfaceDark,
    onSurface: Colors.white,
    surfaceContainerHighest: QyColors.neutral800,
    onSurfaceVariant: QyColors.neutral400,
    outline: QyColors.neutral600,
    outlineVariant: QyColors.neutral700,
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: Colors.white,
    onInverseSurface: QyColors.neutral900,
    inversePrimary: QyColors.primary900,
  );
}
