// QYENOS — Core DI: App-scoped Providers
// App-scoped Riverpod providers with SharedPreferences session persistence across refreshes.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:qyenos/core/routing/route_guards.dart';
import 'package:qyenos/features/auth/domain/models/user_role.dart';
import 'package:qyenos/features/auth/domain/models/phone_auth_state.dart';
import 'package:qyenos/features/auth/presentation/providers/phone_auth_provider.dart';

// ── Onboarding State (Persisted) ──────────────────────────────
final onboardingCompletedProvider = StateNotifierProvider<OnboardingNotifier, bool>((ref) {
  return OnboardingNotifier();
});

class OnboardingNotifier extends StateNotifier<bool> {
  OnboardingNotifier() : super(false) {
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool('qyenos_onboarding_completed') ?? false;
  }

  Future<void> completeOnboarding() async {
    state = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('qyenos_onboarding_completed', true);
  }
}

// ── Active User Role (Persisted) ──────────────────────────────
final activeRoleProvider = StateNotifierProvider<ActiveRoleNotifier, UserRole>((ref) {
  return ActiveRoleNotifier();
});

class ActiveRoleNotifier extends StateNotifier<UserRole> {
  ActiveRoleNotifier() : super(UserRole.farmer) {
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    final roleName = prefs.getString('qyenos_active_role');
    if (roleName != null) {
      state = UserRole.values.firstWhere(
        (r) => r.name == roleName,
        orElse: () => UserRole.farmer,
      );
    }
  }

  Future<void> setRole(UserRole role) async {
    state = role;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('qyenos_active_role', role.name);
  }
}

// ── Auth State (Persisted) ────────────────────────────────────
// Loop 031 & 035: Persistent auth state watching SharedPreferences + FirebaseAuth stream.

final authStateProvider = StreamProvider<QyUser?>((ref) async* {
  final phoneState = ref.watch(phoneAuthProvider);
  final hasCompletedOnboarding = ref.watch(onboardingCompletedProvider);
  final prefs = await SharedPreferences.getInstance();

  final isPersistedAuth = prefs.getBool('qyenos_is_authenticated') ?? false;
  final persistedOnboarding = prefs.getBool('qyenos_onboarding_completed') ?? hasCompletedOnboarding;

  // If Phone Auth just verified (or dev bypass verified), persist and emit
  if (phoneState.status == PhoneAuthStatus.verified) {
    await prefs.setBool('qyenos_is_authenticated', true);
    yield QyUser(
      uid: 'dev-authenticated-user',
      hasCompletedOnboarding: persistedOnboarding,
    );
    return;
  }

  // Check if session was previously persisted across browser refresh
  if (isPersistedAuth) {
    yield QyUser(
      uid: 'dev-authenticated-user',
      hasCompletedOnboarding: persistedOnboarding,
    );
    return;
  }

  // Otherwise listen to real FirebaseAuth stream
  await for (final user in FirebaseAuth.instance.authStateChanges()) {
    if (user != null) {
      await prefs.setBool('qyenos_is_authenticated', true);
      yield QyUser(
        uid: user.uid,
        hasCompletedOnboarding: persistedOnboarding,
      );
    } else {
      yield null;
    }
  }
});

// ── Logout Functionality ─────────────────────────────────────
Future<void> logoutUser(WidgetRef ref) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('qyenos_is_authenticated');
  await FirebaseAuth.instance.signOut();
  ref.read(phoneAuthProvider.notifier).resetToPhoneInput();
}

// ── Active Farm ───────────────────────────────────────────────
final activeFarmIdProvider = StateProvider<String?>((ref) => null);

// ── Theme Mode ────────────────────────────────────────────────
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);

// ── Locale ────────────────────────────────────────────────────
final localeProvider = StateProvider<Locale>((ref) => const Locale('en'));

// ── Connectivity ─────────────────────────────────────────────
final isOnlineProvider = StateProvider<bool>((ref) => true);
