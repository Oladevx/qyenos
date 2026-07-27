// QYENOS — Torture Test: Recommendation Agent Cascade Failure & Circuit Breaker
// Simulates 20 consecutive errors → breaker trip → fallback → cooldown → resume

import 'dart:async';
import 'package:flutter_test/flutter_test.dart';

enum BreakerState { closed, open, halfOpen }

class CircuitBreaker {
  BreakerState state = BreakerState.closed;
  int failureCount = 0;
  final int threshold;
  final Duration cooldown;
  DateTime? lastFailure;

  CircuitBreaker({this.threshold = 5, this.cooldown = const Duration(seconds: 2)});

  bool get isOpen => state == BreakerState.open;

  Future<T> execute<T>(Future<T> Function() action, T Function() fallback) async {
    if (state == BreakerState.open) {
      if (lastFailure != null && DateTime.now().difference(lastFailure!) > cooldown) {
        state = BreakerState.halfOpen;
      } else {
        return fallback();
      }
    }

    try {
      final result = await action();
      // Success: reset
      failureCount = 0;
      state = BreakerState.closed;
      return result;
    } catch (e) {
      failureCount++;
      lastFailure = DateTime.now();
      if (failureCount >= threshold) {
        state = BreakerState.open;
      }
      return fallback();
    }
  }
}

void main() {
  group('TORTURE TEST: AI Agent Cascade Failure & Circuit Breaker', () {
    test('20 Consecutive Errors → Breaker Trip → Fallback → Cooldown → Resume', () async {
      final breaker = CircuitBreaker(threshold: 5, cooldown: const Duration(milliseconds: 100));
      int agentCalls = 0;
      int fallbackCalls = 0;

      Future<String> agentCall(bool shouldFail) async {
        agentCalls++;
        if (shouldFail) throw Exception('Agent unavailable');
        return 'agent_result';
      }

      String fallback() {
        fallbackCalls++;
        return 'fallback_result';
      }

      // Phase 1: 20 consecutive failures
      for (int i = 0; i < 20; i++) {
        final result = await breaker.execute(() => agentCall(true), fallback);
        expect(result, equals('fallback_result'));
      }

      // Breaker should be open after threshold
      expect(breaker.isOpen, isTrue, reason: 'Breaker must be open after 5+ failures');
      expect(fallbackCalls, greaterThan(0), reason: 'Fallback must have been used');

      // Phase 2: Wait for cooldown
      await Future.delayed(const Duration(milliseconds: 150));

      // Phase 3: Agent recovers — next call should succeed via half-open
      final recovered = await breaker.execute(() => agentCall(false), fallback);
      expect(recovered, equals('agent_result'));
      expect(breaker.state, equals(BreakerState.closed), reason: 'Breaker must reset after success');
    });
  });
}
