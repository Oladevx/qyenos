// QYENOS — Core DI: App-scoped Providers
// App-scoped Riverpod providers for shared state.
// Cross-feature state: current user, active farm, theme, locale.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/routing/route_guards.dart';
import 'package:qyenos/features/auth/domain/models/phone_auth_state.dart';
import 'package:qyenos/features/auth/presentation/providers/phone_auth_provider.dart';

// ── Onboarding State ──────────────────────────────────────────
final onboardingCompletedProvider = StateProvider<bool>((ref) => false);

// ── Auth State ────────────────────────────────────────────────
// Loop 031 & 035: Watches FirebaseAuth.instance.authStateChanges() + PhoneAuthNotifier.

final authStateProvider = StreamProvider<QyUser?>((ref) async* {
  final phoneState = ref.watch(phoneAuthProvider);
  final hasCompletedOnboarding = ref.watch(onboardingCompletedProvider);

  // If Phone Auth just verified (or dev bypass verified), emit authenticated user
  if (phoneState.status == PhoneAuthStatus.verified) {
    yield QyUser(
      uid: 'dev-authenticated-user',
      hasCompletedOnboarding: hasCompletedOnboarding,
    );
    return;
  }

  // Otherwise listen to real FirebaseAuth stream
  await for (final user in FirebaseAuth.instance.authStateChanges()) {
    if (user != null) {
      yield QyUser(
        uid: user.uid,
        hasCompletedOnboarding: hasCompletedOnboarding,
      );
    } else {
      yield null;
    }
  }
});

// ── Active Farm ───────────────────────────────────────────────
final activeFarmIdProvider = StateProvider<String?>((ref) => null);

// ── Theme Mode ────────────────────────────────────────────────
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);

// ── Locale ────────────────────────────────────────────────────
final localeProvider = StateProvider<Locale>((ref) => const Locale('en'));

// ── Connectivity ─────────────────────────────────────────────
final isOnlineProvider = StateProvider<bool>((ref) => true);
