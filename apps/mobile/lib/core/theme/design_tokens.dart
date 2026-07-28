// QYENOS — Design System: Design Tokens
// Single source of truth for all visual values.
// Every widget must use these tokens — no hardcoded colors/sizes.

import 'package:flutter/material.dart';

// ── Color Palette ─────────────────────────────────────────────

/// QYENOS brand colors — curated for African agriculture context.
/// Primary: Deep forest green (trust, nature, growth)
/// Accent: Warm amber (harvest, energy, market activity)
abstract final class QyColors {
  // Primary — Forest Green family
  static const Color primary50 = Color(0xFFE8F5E9);
  static const Color primary100 = Color(0xFFC8E6C9);
  static const Color primary200 = Color(0xFFA5D6A7);
  static const Color primary300 = Color(0xFF81C784);
  static const Color primary400 = Color(0xFF66BB6A);
  static const Color primary500 = Color(0xFF4CAF50);
  static const Color primary600 = Color(0xFF43A047);
  static const Color primary700 = Color(0xFF388E3C);
  static const Color primary800 = Color(0xFF2E7D32);
  static const Color primary900 = Color(0xFF1B5E20); // Brand primary
  static const Color primaryDark = Color(0xFF0A3D0E);

  // Accent — Warm Amber family
  static const Color accent50 = Color(0xFFFFF8E1);
  static const Color accent100 = Color(0xFFFFECB3);
  static const Color accent200 = Color(0xFFFFE082);
  static const Color accent300 = Color(0xFFFFD54F);
  static const Color accent400 = Color(0xFFFFCA28);
  static const Color accent500 = Color(0xFFFFC107);
  static const Color accent600 = Color(0xFFFFB300);
  static const Color accent700 = Color(0xFFFF8F00); // Brand accent
  static const Color accent800 = Color(0xFFFF6F00);
  static const Color accent900 = Color(0xFFE65100);

  // Neutral — Warm grey
  static const Color neutral50 = Color(0xFFFAF9F7);
  static const Color neutral100 = Color(0xFFF3F1ED);
  static const Color neutral200 = Color(0xFFE8E4DC);
  static const Color neutral300 = Color(0xFFD4CEBC);
  static const Color neutral400 = Color(0xFFB8B09A);
  static const Color neutral500 = Color(0xFF9A9079);
  static const Color neutral600 = Color(0xFF7D745E);
  static const Color neutral700 = Color(0xFF5E5947);
  static const Color neutral800 = Color(0xFF3D3A2E);
  static const Color neutral900 = Color(0xFF1E1C16);

  // Semantic
  static const Color success = Color(0xFF2E7D32);
  static const Color successLight = Color(0xFFE8F5E9);
  static const Color warning = Color(0xFFFF8F00);
  static const Color warningLight = Color(0xFFFFF8E1);
  static const Color error = Color(0xFFC62828);
  static const Color errorLight = Color(0xFFFFEBEE);
  static const Color info = Color(0xFF1565C0);
  static const Color infoLight = Color(0xFFE3F2FD);

  // Surface / Background
  static const Color surfaceLight = Color(0xFFFAF9F7);
  static const Color surfaceDark = Color(0xFF121210);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF1E1E1A);
  static const Color backgroundDark = Color(0xFF0E0E0B);

  // AI / Insight badge
  static const Color accentGold = Color(0xFFFFD700);
  static const Color aiGold = Color(0xFFFFD700);
  static const Color aiGoldLight = Color(0xFFFFF9C4);
}

// ── Spacing Scale ─────────────────────────────────────────────

/// 4px base grid spacing scale.
abstract final class QySpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  static const double xxxl = 32.0;
  static const double huge = 40.0;
  static const double massive = 48.0;
  static const double giant = 64.0;

  // Horizontal page padding
  static const double pagePadding = 20.0;
  static const EdgeInsets pageEdgeInsets = EdgeInsets.symmetric(horizontal: pagePadding);
}

// ── Border Radius ─────────────────────────────────────────────

abstract final class QyRadius {
  static const double sm = 4.0;
  static const double md = 8.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double full = 999.0;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius fullAll = BorderRadius.all(Radius.circular(full));
}

// ── Elevation / Shadow ────────────────────────────────────────

abstract final class QyShadow {
  static const List<BoxShadow> sm = [
    BoxShadow(
      color: Color(0x14000000),
      blurRadius: 4,
      offset: Offset(0, 1),
    ),
  ];

  static const List<BoxShadow> md = [
    BoxShadow(
      color: Color(0x1A000000),
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> lg = [
    BoxShadow(
      color: Color(0x1F000000),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x0F1B5E20), // primary with 6% opacity
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];
}

// ── Animation Durations ───────────────────────────────────────

abstract final class QyDuration {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);
  static const Duration xSlow = Duration(milliseconds: 600);
}

// ── Icon Sizes ────────────────────────────────────────────────

abstract final class QyIconSize {
  static const double sm = 16.0;
  static const double md = 20.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
}
