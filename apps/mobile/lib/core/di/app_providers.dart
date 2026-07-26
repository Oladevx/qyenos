// QYENOS — Core DI: App-scoped Providers
// App-scoped Riverpod providers for shared state.
// Cross-feature state: current user, active farm, theme, locale.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/routing/route_guards.dart';

// ── Auth State ────────────────────────────────────────────────
// Replaced with real FirebaseAuth stream in Loop 031

/// Current authenticated user state (null = signed out).
/// Watches FirebaseAuth.authStateChanges() in Loop 031.
final authStateProvider = StreamProvider<QyUser?>((ref) async* {
  // Stub: always returns null (unauthenticated) until Loop 031
  yield null;
});

// ── Active Farm ───────────────────────────────────────────────
// Replaced with real farm selection in Loop 083

/// The farmer's currently selected farm ID. Null for buyers/logistics.
final activeFarmIdProvider = StateProvider<String?>((ref) => null);

// ── Theme Mode ────────────────────────────────────────────────

final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);

// ── Locale ────────────────────────────────────────────────────

final localeProvider = StateProvider<Locale>((ref) => const Locale('en'));

// ── Connectivity ─────────────────────────────────────────────
// Updated with real stream in Loop 012

final isOnlineProvider = StateProvider<bool>((ref) => true);
