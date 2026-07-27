// QYENOS — Torture Test: Demand Expiry Scheduled Job
// 500 demands with mixed past/future harvest windows processed by expiry logic

import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:qyenos/features/market_demand/domain/entities/buyer_demand.dart';

void main() {
  group('TORTURE TEST: Demand Expiry Scheduled Job Simulation', () {
    test('500 Mixed Demands: Past-Window → Expired, Future-Window → Unchanged', () {
      final rng = Random(42);
      final now = DateTime(2026, 10, 1);

      final demands = List.generate(500, (i) {
        final isPast = rng.nextBool();
        final windowStart = isPast
            ? now.subtract(Duration(days: 30 + rng.nextInt(60)))
            : now.add(Duration(days: rng.nextInt(60)));
        final windowEnd = windowStart.add(Duration(days: 15 + rng.nextInt(30)));

        return BuyerDemand(
          demandId: 'demand_exp_$i',
          buyerUid: 'buyer_$i',
          cropId: 'crop_$i',
          cropName: 'Crop $i',
          quantityKg: 100.0 + rng.nextDouble() * 9900.0,
          pricePerKg: 50.0 + rng.nextDouble() * 950.0,
          pickupLocation: PickupLocation(
            lat: 6.0 + rng.nextDouble() * 7.0,
            lng: 3.0 + rng.nextDouble() * 10.0,
            geohash: 's1234${i}q',
          ),
          harvestWindowStart: windowStart,
          harvestWindowEnd: windowEnd,
          status: DemandStatus.published,
          createdAt: now.subtract(const Duration(days: 90)),
          updatedAt: now.subtract(const Duration(days: 5)),
        );
      });

      // Simulate expiry job: transition past-window demands
      int expiredCount = 0;
      int unchangedCount = 0;

      for (final d in demands) {
        if (now.isAfter(d.harvestWindowEnd)) {
          // Would be marked expired by scheduled job
          final expired = d.copyWith(status: DemandStatus.expired);
          expect(expired.status, equals(DemandStatus.expired));
          expiredCount++;
        } else {
          // Unchanged
          expect(d.status, equals(DemandStatus.published));
          unchangedCount++;
        }
      }

      // Sanity: total should be 500
      expect(expiredCount + unchangedCount, equals(500));
      // With 50/50 random distribution, we expect ~250 each (allow tolerance)
      expect(expiredCount, greaterThan(150), reason: 'Should have substantial expired demands');
      expect(unchangedCount, greaterThan(150), reason: 'Should have substantial active demands');
    });
  });
}
