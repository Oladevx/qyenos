// QYENOS — Loop 007 Widget Tests: GoRouter Routing Skeleton & Guards
// Tests redirect scenarios: unauthenticated -> /auth, authenticated -> /home, onboarding -> /onboarding.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import 'package:qyenos/core/routing/app_router.dart';
import 'package:qyenos/core/routing/route_guards.dart';

class MockGoRouterState extends Mock implements GoRouterState {}

void main() {
  group('Route Guards', () {
    late MockGoRouterState stateMock;

    setUp(() {
      stateMock = MockGoRouterState();
    });

    test('Unauthenticated user is redirected to /auth', () {
      when(() => stateMock.matchedLocation).thenReturn('/home');
      const authState = AsyncValue<QyUser?>.data(null);

      final result = routeGuard(stateMock, authState);
      expect(result, QyRoutes.auth);
    });

    test('Authenticated user on /auth is redirected to /home', () {
      when(() => stateMock.matchedLocation).thenReturn('/auth');
      const user = QyUser(uid: '123', hasCompletedOnboarding: true);
      const authState = AsyncValue<QyUser?>.data(user);

      final result = routeGuard(stateMock, authState);
      expect(result, QyRoutes.home);
    });

    test('User with incomplete onboarding is redirected to /onboarding', () {
      when(() => stateMock.matchedLocation).thenReturn('/home');
      const user = QyUser(uid: '123', hasCompletedOnboarding: false);
      const authState = AsyncValue<QyUser?>.data(user);

      final result = routeGuard(stateMock, authState);
      expect(result, QyRoutes.onboarding);
    });

    test('Authenticated & onboarded user accessing /home is allowed (null redirect)', () {
      when(() => stateMock.matchedLocation).thenReturn('/home');
      const user = QyUser(uid: '123', hasCompletedOnboarding: true);
      const authState = AsyncValue<QyUser?>.data(user);

      final result = routeGuard(stateMock, authState);
      expect(result, isNull);
    });

    test('Loading auth state sends user to splash screen', () {
      when(() => stateMock.matchedLocation).thenReturn('/home');
      const authState = AsyncValue<QyUser?>.loading();

      final result = routeGuard(stateMock, authState);
      expect(result, QyRoutes.splash);
    });
  });
}
