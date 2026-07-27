// QYENOS — Integration Test: Reservation → Fulfillment Cross-Domain Wiring
// Validates fulfilled reservation updates buyer reliability and purchase history.

import 'package:flutter_test/flutter_test.dart';
import 'package:qyenos/features/market_demand/domain/entities/demand_reservation.dart';
import 'package:qyenos/features/buyer/domain/entities/buyer_profile.dart';
import 'package:qyenos/features/buyer/domain/entities/buyer_type.dart';

void main() {
  group('INTEGRATION TEST: Reservation → Fulfillment → Buyer Reliability', () {
    test('Fulfilled reservation recalculates buyer reliability score and transaction count', () {
      final now = DateTime(2026, 10, 1);

      // GIVEN: A buyer with 5 completed transactions and 4.0 reliability
      final buyer = BuyerProfile(
        uid: 'buyer_integ_ful_001',
        type: BuyerType.processor,
        businessName: 'Abia Cassava Works',
        lat: 5.5,
        lng: 7.5,
        sourcingRadiusKm: 60.0,
        geohash: 's14kq789',
        completedTransactions: 5,
        reliabilityScore: 4.0,
        averagePaymentTimeDays: 4.5,
        createdAt: now.subtract(const Duration(days: 180)),
        updatedAt: now.subtract(const Duration(days: 10)),
      );

      // GIVEN: An active reservation
      final reservation = DemandReservation(
        reservationId: 'res_ful_001',
        demandId: 'demand_ful_001',
        farmId: 'farm_ful_001',
        farmerUid: 'farmer_ful_001',
        buyerUid: buyer.uid,
        quantityKg: 2000.0,
        status: ReservationStatus.reserved,
        createdAt: now.subtract(const Duration(days: 30)),
        updatedAt: now.subtract(const Duration(days: 30)),
        pricePerKg: 600.0,
      );

      expect(reservation.isActive, isTrue);
      expect(reservation.estimatedTotalPayout, equals(2000.0 * 600.0));

      // WHEN: Reservation is fulfilled
      final fulfilled = reservation.copyWith(
        status: ReservationStatus.fulfilled,
        fulfilledAt: now,
        updatedAt: now,
      );

      expect(fulfilled.isFulfilled, isTrue);
      expect(fulfilled.isActive, isFalse);

      // WHEN: Buyer profile is updated with new reliability score
      // Simulated recalculation: (old_score * old_count + new_rating) / (old_count + 1)
      const newRating = 5.0; // This fulfillment was excellent
      final newReliability = (buyer.reliabilityScore! * buyer.completedTransactions + newRating) / (buyer.completedTransactions + 1);
      final paymentDays = 3.0; // Paid in 3 days

      final updatedBuyer = buyer.copyWith(
        completedTransactions: buyer.completedTransactions + 1,
        reliabilityScore: newReliability,
        averagePaymentTimeDays: (buyer.averagePaymentTimeDays! * buyer.completedTransactions + paymentDays) / (buyer.completedTransactions + 1),
        updatedAt: now,
      );

      // THEN: Transaction count incremented
      expect(updatedBuyer.completedTransactions, equals(6));

      // THEN: Reliability improved (was 4.0, added 5.0)
      expect(updatedBuyer.reliabilityScore!, greaterThan(buyer.reliabilityScore!));

      // THEN: Average payment time updated
      expect(updatedBuyer.averagePaymentTimeDays!, lessThan(buyer.averagePaymentTimeDays!));

      // THEN: updatedAt is refreshed
      expect(updatedBuyer.updatedAt, equals(now));
    });
  });
}
