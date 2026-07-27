// QYENOS — Property-Based Test: Buyer Demand Invariants
// Tests mathematical invariants across 1,000 randomized input generations:
// Invariant 1: 0 <= remainingQuantityKg <= totalQuantityKg
// Invariant 2: isFullyReserved <=> remainingQuantityKg == 0
// Invariant 3: remainingQuantityKg + reservedQuantityKg == totalQuantityKg (within clamp)

import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:qyenos/features/market_demand/domain/entities/buyer_demand.dart';

void main() {
  group('PROPERTY-BASED TEST: Buyer Demand Mathematical Invariants', () {
    test('PBT: 1,000 Random Input Invariant Enforcement', () {
      final rand = Random(42); // Seeded for deterministic property execution

      for (int i = 0; i < 1000; i++) {
        final totalKg = (rand.nextDouble() * 100000).abs();
        final reservedKg = (rand.nextDouble() * 120000).abs(); // Can exceed total to test clamping

        final demand = BuyerDemand(
          demandId: 'd_$i',
          buyerUid: 'b_$i',
          cropId: 'crop_$i',
          cropName: 'Crop',
          quantityKg: totalKg,
          pricePerKg: rand.nextDouble() * 1000,
          pickupLocation: const PickupLocation(lat: 0, lng: 0, geohash: 's30'),
          harvestWindowStart: DateTime.now(),
          harvestWindowEnd: DateTime.now().add(const Duration(days: 30)),
          status: DemandStatus.published,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          reservedQuantityKg: reservedKg,
        );

        // INVARIANT 1: Remaining capacity is bounded between 0.0 and totalKg
        expect(demand.remainingQuantityKg, greaterThanOrEqualTo(0.0));
        expect(demand.remainingQuantityKg, lessThanOrEqualTo(totalKg));

        // INVARIANT 2: isFullyReserved is true iff remainingQuantityKg == 0.0
        if (demand.remainingQuantityKg == 0.0) {
          expect(demand.isFullyReserved, isTrue);
        } else {
          expect(demand.isFullyReserved, isFalse);
        }

        // INVARIANT 3: Non-clamped relationship when reserved <= total
        if (reservedKg <= totalKg) {
          expect(
            (demand.remainingQuantityKg + demand.reservedQuantityKg - totalKg).abs(),
            lessThan(1e-5),
          );
        }
      }
    });
  });
}
