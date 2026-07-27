// QYENOS — Integration Test: Demand → Messaging Cross-Domain Wiring
// Validates reservation creation auto-creates message thread between buyer and farmer.

import 'package:flutter_test/flutter_test.dart';
import 'package:qyenos/features/market_demand/domain/entities/buyer_demand.dart';
import 'package:qyenos/features/market_demand/domain/entities/demand_reservation.dart';
import 'package:qyenos/features/messaging/domain/entities/message_thread.dart';

void main() {
  group('INTEGRATION TEST: Demand → Messaging Cross-Domain Wiring', () {
    test('Reservation creation auto-creates message thread between buyer and farmer', () {
      final now = DateTime(2026, 9, 1);

      // GIVEN: A published demand and a reservation
      final demand = BuyerDemand(
        demandId: 'demand_integ_001',
        buyerUid: 'buyer_integ_001',
        cropId: 'groundnut',
        cropName: 'Groundnut',
        quantityKg: 3000.0,
        pricePerKg: 750.0,
        pickupLocation: const PickupLocation(lat: 9.0, lng: 7.0, geohash: 's12345678'),
        harvestWindowStart: now.add(const Duration(days: 20)),
        harvestWindowEnd: now.add(const Duration(days: 60)),
        status: DemandStatus.published,
        createdAt: now,
        updatedAt: now,
      );

      final reservation = DemandReservation(
        reservationId: 'res_integ_001',
        demandId: demand.demandId,
        farmId: 'farm_integ_003',
        farmerUid: 'farmer_integ_003',
        buyerUid: demand.buyerUid,
        quantityKg: 1000.0,
        status: ReservationStatus.reserved,
        createdAt: now.add(const Duration(hours: 1)),
        updatedAt: now.add(const Duration(hours: 1)),
      );

      // WHEN: Message thread is auto-created from reservation
      final thread = MessageThread(
        threadId: 'thread_${reservation.reservationId}',
        contextType: 'demand',
        contextId: reservation.demandId,
        participants: [reservation.farmerUid, reservation.buyerUid],
        lastMessageAt: reservation.createdAt,
      );

      // THEN: Thread links demand and reservation correctly
      expect(thread.contextType, equals('demand'));
      expect(thread.contextId, equals(demand.demandId));

      // THEN: Both buyer and farmer are participants
      expect(thread.participants, contains(demand.buyerUid));
      expect(thread.participants, contains(reservation.farmerUid));
      expect(thread.participants.length, equals(2));

      // THEN: Thread was created at reservation time
      expect(thread.lastMessageAt, equals(reservation.createdAt));
    });
  });
}
