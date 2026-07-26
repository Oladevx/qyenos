// QYENOS — Core Routing: Route Guards
// Auth and role-based access control via GoRouter redirect.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:qyenos/core/routing/app_router.dart';

// ── Stub User model (replaced in Loop 031 — Auth feature) ─────

/// Temporary stub. Replaced with real Firebase User wrapper in Loop 031.
class QyUser {
  const QyUser({required this.uid, required this.hasCompletedOnboarding});
  final String uid;
  final bool hasCompletedOnboarding;
}

// ── Route Guard ───────────────────────────────────────────────

/// Main route guard — called by GoRouter's redirect on every navigation.
/// Returns a redirect path string, or null to allow navigation.
String? routeGuard(
  GoRouterState state,
  AsyncValue<QyUser?> authState,
) {
  // While auth is loading, stay on splash
  if (authState.isLoading) return QyRoutes.splash;

  final isAuthenticated = authState.valueOrNull != null;
  final isOnAuthPath = state.matchedLocation.startsWith('/auth');
  final isOnSplash = state.matchedLocation == QyRoutes.splash;
  final isOnOnboarding = state.matchedLocation.startsWith('/onboarding');

  // Not authenticated → send to auth
  if (!isAuthenticated && !isOnAuthPath && !isOnSplash) {
    return QyRoutes.auth;
  }

  // Authenticated but on auth path → send to home
  if (isAuthenticated && (isOnAuthPath || isOnSplash)) {
    return QyRoutes.home;
  }

  // Authenticated, onboarding not completed → send to onboarding
  final user = authState.valueOrNull;
  if (isAuthenticated &&
      user != null &&
      !user.hasCompletedOnboarding &&
      !isOnOnboarding) {
    return QyRoutes.onboarding;
  }

  return null; // Allow navigation
}
