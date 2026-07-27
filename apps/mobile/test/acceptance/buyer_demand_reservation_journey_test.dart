// QYENOS — Acceptance Test: Buyer Demand Creation & Farmer Supply Reservation Journey
// Validates end-to-end BDD user story:
// GIVEN a buyer creating a market demand with quality grade specs
// WHEN published live to local farmers
// THEN farmers discover, reserve supply, fulfill commitment, and update reliability score.

import 'package:flutter_test/flutter_test.dart';
import 'package:qyenos/features/market_demand/domain/entities/buyer_demand.dart';
import 'package:qyenos/features/market_demand/domain/entities/demand_reservation.dart';

void main() {
  group('ACCEPTANCE TEST: Buyer Market Demand & Supply Reservation Journey', () {
    test('BDD Scenario: Draft demand -> Publish -> Reserve 50% -> Reserve 50% -> Fulfilled', () {
      final now = DateTime(2026, 8, 1);

      // 1. GIVEN: Buyer creates a draft demand for 10,000 kg Maize @ ₦450/kg
      var demand = BuyerDemand(
        demandId: 'demand_bdd_1',
        buyerUid: 'buyer_bdd_1',
        cropId: 'maize',
        cropName: 'Maize',
        quantityKg: 10000,
        pricePerKg: 450,
        pickupLocation: const PickupLocation(lat: 9.0765, lng: 7.3986, geohash: 's301234'),
        harvestWindowStart: now.add(const Duration(days: 10)),
        harvestWindowEnd: now.add(const Duration(days: 40)),
        status: DemandStatus.draft,
        createdAt: now,
        updatedAt: now,
        qualityRequirements: const QualityRequirements(
          grade: 'Grade A',
          certificationRequired: true,
        ),
      );

      // THEN: Status is draft, 0 reserved
      expect(demand.status, equals(DemandStatus.draft));
      expect(demand.remainingQuantityKg, equals(10000.0));

      // 2. WHEN: Buyer publishes demand live
      demand = demand.copyWith(status: DemandStatus.published);

      // THEN: Status is published, readable by farmers
      expect(demand.isPublished, isTrue);

      // 3. WHEN: Farmer 1 reserves 6,000 kg supply
      var res1 = DemandReservation(
        reservationId: 'res_1',
        demandId: demand.demandId,
        farmId: 'farm_1',
        farmerUid: 'farmer_1',
        buyerUid: demand.buyerUid,
        quantityKg: 6000,
        status: ReservationStatus.reserved,
        createdAt: now,
        updatedAt: now,
        pricePerKg: demand.pricePerKg,
      );

      demand = demand.copyWith(reservedQuantityKg: demand.reservedQuantityKg + res1.quantityKg);

      // THEN: Remaining capacity is 4,000 kg (60% committed)
      expect(demand.remainingQuantityKg, equals(4000.0));
      expect(res1.estimatedTotalPayout, equals(2700000.0)); // 6000 * 450 = 2.7M NGN

      // 4. WHEN: Farmer 2 reserves remaining 4,000 kg supply
      var res2 = DemandReservation(
        reservationId: 'res_2',
        demandId: demand.demandId,
        farmId: 'farm_2',
        farmerUid: 'farmer_2',
        buyerUid: demand.buyerUid,
        quantityKg: 4000,
        status: ReservationStatus.reserved,
        createdAt: now,
        updatedAt: now,
        pricePerKg: demand.pricePerKg,
      );

      demand = demand.copyWith(reservedQuantityKg: demand.reservedQuantityKg + res2.quantityKg);

      // THEN: Demand is fully reserved (0 remaining capacity)
      expect(demand.remainingQuantityKg, equals(0.0));
      expect(demand.isFullyReserved, isTrue);

      // 5. WHEN: Both reservations are marked as fulfilled upon delivery
      res1 = res1.copyWith(status: ReservationStatus.fulfilled, fulfilledAt: now.add(const Duration(days: 20)));
      res2 = res2.copyWith(status: ReservationStatus.fulfilled, fulfilledAt: now.add(const Duration(days: 22)));

      // THEN: Both reservations are fulfilled
      expect(res1.isFulfilled, isTrue);
      expect(res2.isFulfilled, isTrue);
    });
  });
}
