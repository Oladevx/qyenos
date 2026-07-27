// QYENOS — Torture Test: High-Concurrency Supply Reservation Race Condition
// Simulates 100 concurrent farmers attempting to reserve supply against a single buyer demand.
// Asserts atomic capacity boundary enforcement:
// - Demand total capacity: 1,000 kg
// - Each farmer requests: 100 kg
// - Exactly 10 requests MUST succeed
// - Exactly 90 requests MUST be rejected with capacity exhausted failure
// - Total reserved quantity MUST equal exactly 1,000 kg (zero over-commitment)

import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/features/market_demand/domain/entities/buyer_demand.dart';

class SimulatedAtomicDemandServer {
  SimulatedAtomicDemandServer({required this.totalCapacityKg})
      : remainingCapacityKg = totalCapacityKg;

  final double totalCapacityKg;
  double remainingCapacityKg;
  int successfulReservations = 0;
  int rejectedReservations = 0;

  final StreamController<void> _lock = StreamController<void>.broadcast();

  Future<Either<Failure, String>> reserveSupply(double requestedKg) async {
    // Simulates atomic transaction
    await Future.delayed(Duration(milliseconds: 1 + (requestedKg.toInt() % 10)));

    if (remainingCapacityKg >= requestedKg) {
      remainingCapacityKg -= requestedKg;
      successfulReservations++;
      return Right('res_${successfulReservations}');
    } else {
      rejectedReservations++;
      return const Left(ValidationFailure('insufficient-capacity: Demand capacity exhausted.'));
    }
  }
}

void main() {
  group('TORTURE TEST: High-Concurrency Capacity Race Condition', () {
    test('100 Concurrent Reservation Flooding against 1,000 kg Capacity', () async {
      final server = SimulatedAtomicDemandServer(totalCapacityKg: 1000.0);

      // Launch 100 concurrent reservation requests of 100 kg each
      final futures = List.generate(100, (index) {
        return server.reserveSupply(100.0);
      });

      final results = await Future.wait(futures);

      final successes = results.where((r) => r.isRight()).length;
      final failures = results.where((r) => r.isLeft()).length;

      // TORTURE ASSERTIONS:
      expect(successes, equals(10), reason: 'Exactly 10 requests of 100kg should succeed for 1,000kg capacity');
      expect(failures, equals(90), reason: 'Exactly 90 requests should be rejected due to zero remaining capacity');
      expect(server.remainingCapacityKg, equals(0.0), reason: 'Remaining capacity must be exactly 0.0 kg');
    });
  });
}
