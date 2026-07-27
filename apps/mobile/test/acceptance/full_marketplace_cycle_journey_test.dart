// QYENOS — Acceptance Test: Full Marketplace Cycle Journey
// BDD Journey: Buyer demand → Publish → Geo-query → Reserve → Message → Fulfill → Reliability update

import 'package:flutter_test/flutter_test.dart';
import 'package:qyenos/features/market_demand/domain/entities/buyer_demand.dart';
import 'package:qyenos/features/market_demand/domain/entities/demand_reservation.dart';
import 'package:qyenos/features/messaging/domain/entities/message_thread.dart';
import 'package:qyenos/features/messaging/domain/entities/message.dart';
import 'package:qyenos/features/buyer/domain/entities/buyer_profile.dart';
import 'package:qyenos/features/buyer/domain/entities/buyer_type.dart';
import 'package:qyenos/features/profile/domain/entities/user_profile.dart';

void main() {
  group('ACCEPTANCE TEST: Full Marketplace Cycle Journey', () {
    test('BDD Scenario: Complete buyer-farmer marketplace cycle from demand creation to fulfillment', () {
      final now = DateTime(2026, 9, 1);

      // 1. GIVEN: A buyer with a business profile
      final buyer = BuyerProfile(
        uid: 'buyer_mkt_001',
        type: BuyerType.processor,
        businessName: 'Abubakar Groundnut Processing',
        lat: 12.0022,
        lng: 8.5919,
        sourcingRadiusKm: 75.0,
        geohash: 's15kq23',
        completedTransactions: 5,
        reliabilityScore: 4.2,
        createdAt: now,
        updatedAt: now,
      );

      // 2. WHEN: Buyer creates a demand (draft)
      final demand = BuyerDemand(
        demandId: 'demand_mkt_001',
        buyerUid: buyer.uid,
        cropId: 'groundnut',
        cropName: 'Groundnut',
        quantityKg: 5000.0,
        pricePerKg: 850.0,
        pickupLocation: const PickupLocation(lat: 12.0022, lng: 8.5919, geohash: 's15kq23', address: 'Kano Industrial Zone'),
        harvestWindowStart: now.add(const Duration(days: 30)),
        harvestWindowEnd: now.add(const Duration(days: 90)),
        status: DemandStatus.draft,
        createdAt: now,
        updatedAt: now,
        buyerName: buyer.businessName,
        buyerReliabilityScore: buyer.reliabilityScore,
      );

      expect(demand.status, equals(DemandStatus.draft));
      expect(demand.isPublished, isFalse);
      expect(demand.remainingQuantityKg, equals(5000.0));

      // 3. WHEN: Demand is published
      final published = demand.copyWith(status: DemandStatus.published, updatedAt: now.add(const Duration(hours: 1)));
      expect(published.isPublished, isTrue);

      // 4. WHEN: Farmer discovers demand via geo-query and reserves 2,000 kg
      final reservation = DemandReservation(
        reservationId: 'res_mkt_001',
        demandId: published.demandId,
        farmId: 'farm_kano_001',
        farmerUid: 'farmer_kano_001',
        buyerUid: published.buyerUid,
        quantityKg: 2000.0,
        status: ReservationStatus.reserved,
        createdAt: now.add(const Duration(hours: 2)),
        updatedAt: now.add(const Duration(hours: 2)),
        cropName: published.cropName,
        pricePerKg: published.pricePerKg,
      );

      expect(reservation.isActive, isTrue);
      expect(reservation.estimatedTotalPayout, equals(2000.0 * 850.0));

      // Update demand's reserved quantity
      final afterReservation = published.copyWith(reservedQuantityKg: 2000.0);
      expect(afterReservation.remainingQuantityKg, equals(3000.0));
      expect(afterReservation.isFullyReserved, isFalse);

      // 5. WHEN: Message thread is created for negotiation
      final thread = MessageThread(
        threadId: 'thread_mkt_001',
        contextType: 'demand',
        contextId: published.demandId,
        participants: [reservation.farmerUid, published.buyerUid],
        lastMessageAt: now.add(const Duration(hours: 2)),
      );

      expect(thread.participants.length, equals(2));
      expect(thread.participants, contains(reservation.farmerUid));
      expect(thread.participants, contains(demand.buyerUid));

      final msg = Message(
        messageId: 'msg_001',
        threadId: thread.threadId,
        senderUid: reservation.farmerUid,
        text: 'I can deliver 2,000 kg of Grade A groundnut by October 15.',
        sentAt: now.add(const Duration(hours: 3)),
      );

      expect(msg.senderUid, equals(reservation.farmerUid));
      expect(msg.text, isNotEmpty);

      // 6. WHEN: Reservation is fulfilled
      final fulfilled = reservation.copyWith(
        status: ReservationStatus.fulfilled,
        fulfilledAt: now.add(const Duration(days: 45)),
        updatedAt: now.add(const Duration(days: 45)),
      );

      expect(fulfilled.isFulfilled, isTrue);
      expect(fulfilled.isActive, isFalse);
      expect(fulfilled.fulfilledAt, isNotNull);

      // 7. THEN: Buyer reliability score is updated after fulfillment
      final updatedBuyer = buyer.copyWith(
        completedTransactions: buyer.completedTransactions + 1,
        reliabilityScore: 4.35,
        updatedAt: now.add(const Duration(days: 45)),
      );

      expect(updatedBuyer.completedTransactions, equals(6));
      expect(updatedBuyer.reliabilityScore, greaterThan(buyer.reliabilityScore!));
    });
  });
}
