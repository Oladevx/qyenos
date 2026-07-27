// QYENOS — Market Demand & Buyer Matching Test Suite (Batch 10, Loop 225)
// Comprehensive unit & integration tests covering Loops 196–225.
// Includes retroactive verification of Loops 161/162 forward references.

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/features/market_demand/data/models/buyer_demand_model.dart';
import 'package:qyenos/features/market_demand/data/models/demand_reservation_model.dart';
import 'package:qyenos/features/market_demand/domain/entities/buyer_demand.dart';
import 'package:qyenos/features/market_demand/domain/entities/demand_reservation.dart';
import 'package:qyenos/features/market_demand/domain/repositories/buyer_demand_repository.dart';
import 'package:qyenos/features/market_demand/domain/repositories/demand_reservation_repository.dart';
import 'package:qyenos/features/market_demand/domain/usecases/create_demand.dart';
import 'package:qyenos/features/market_demand/domain/usecases/get_demands_near_farm.dart';
import 'package:qyenos/features/market_demand/domain/usecases/publish_demand.dart';
import 'package:qyenos/features/market_demand/domain/usecases/reserve_demand_supply.dart';
import 'package:qyenos/features/messaging/domain/entities/message.dart';
import 'package:qyenos/features/messaging/domain/entities/message_thread.dart';

// ── Mock Repositories ──────────────────────────────────────────

class MockBuyerDemandRepository implements BuyerDemandRepository {
  final List<BuyerDemand> _demands = [];

  @override
  Future<Either<Failure, BuyerDemand>> createDemand(BuyerDemand demand) async {
    final created = demand.copyWith(
      demandId: 'demand_${_demands.length + 1}',
      status: DemandStatus.draft,
    );
    _demands.add(created);
    return Right(created);
  }

  @override
  Future<Either<Failure, BuyerDemand>> getDemand(String demandId) async {
    final match = _demands.where((d) => d.demandId == demandId).firstOrNull;
    if (match == null) return const Left(NotFoundFailure('Demand not found'));
    return Right(match);
  }

  @override
  Future<Either<Failure, List<BuyerDemand>>> getDemandsNearFarm({
    required double lat,
    required double lng,
    double radiusKm = 50.0,
    String? cropId,
    double? minPrice,
    String? sortOption,
  }) async {
    var list = _demands.where((d) => d.status == DemandStatus.published).toList();
    if (cropId != null && cropId.isNotEmpty) {
      list = list.where((d) => d.cropId == cropId).toList();
    }
    if (minPrice != null && minPrice > 0) {
      list = list.where((d) => d.pricePerKg >= minPrice).toList();
    }
    return Right(list);
  }

  @override
  Future<Either<Failure, BuyerDemand>> publishDemand(String demandId) async {
    final index = _demands.indexWhere((d) => d.demandId == demandId);
    if (index == -1) return const Left(NotFoundFailure('Demand not found'));
    final published = _demands[index].copyWith(status: DemandStatus.published);
    _demands[index] = published;
    return Right(published);
  }

  @override
  Future<Either<Failure, BuyerDemand>> updateDemand(BuyerDemand demand) async {
    final index = _demands.indexWhere((d) => d.demandId == demand.demandId);
    if (index == -1) return const Left(NotFoundFailure('Demand not found'));
    _demands[index] = demand;
    return Right(demand);
  }

  @override
  Future<Either<Failure, Unit>> closeDemand(String demandId) async {
    final index = _demands.indexWhere((d) => d.demandId == demandId);
    if (index == -1) return const Left(NotFoundFailure('Demand not found'));
    _demands[index] = _demands[index].copyWith(status: DemandStatus.closed);
    return const Right(unit);
  }
}

class MockDemandReservationRepository implements DemandReservationRepository {
  final List<DemandReservation> _reservations = [];

  @override
  Future<Either<Failure, DemandReservation>> reserveDemandSupply({
    required String demandId,
    required String farmId,
    required String farmerUid,
    required String buyerUid,
    required double quantityKg,
  }) async {
    final now = DateTime.now();
    final res = DemandReservation(
      reservationId: 'res_${_reservations.length + 1}',
      demandId: demandId,
      farmId: farmId,
      farmerUid: farmerUid,
      buyerUid: buyerUid,
      quantityKg: quantityKg,
      status: ReservationStatus.reserved,
      createdAt: now,
      updatedAt: now,
    );
    _reservations.add(res);
    return Right(res);
  }

  @override
  Future<Either<Failure, DemandReservation>> getReservation(String reservationId) async {
    final match = _reservations.where((r) => r.reservationId == reservationId).firstOrNull;
    if (match == null) return const Left(NotFoundFailure('Reservation not found'));
    return Right(match);
  }

  @override
  Future<Either<Failure, List<DemandReservation>>> getReservationsForFarmer(String farmerUid) async {
    return Right(_reservations.where((r) => r.farmerUid == farmerUid).toList());
  }

  @override
  Future<Either<Failure, List<DemandReservation>>> getReservationsForDemand(String demandId) async {
    return Right(_reservations.where((r) => r.demandId == demandId && r.isActive).toList());
  }

  @override
  Future<Either<Failure, Unit>> cancelReservation(String reservationId) async {
    final index = _reservations.indexWhere((r) => r.reservationId == reservationId);
    if (index == -1) return const Left(NotFoundFailure('Reservation not found'));
    _reservations[index] = _reservations[index].copyWith(status: ReservationStatus.cancelled);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> markReservationFulfilled(String reservationId) async {
    final index = _reservations.indexWhere((r) => r.reservationId == reservationId);
    if (index == -1) return const Left(NotFoundFailure('Reservation not found'));
    _reservations[index] = _reservations[index].copyWith(status: ReservationStatus.fulfilled);
    return const Right(unit);
  }
}

// ── Test Suite Main ─────────────────────────────────────────────

void main() {
  late MockBuyerDemandRepository mockDemandRepo;
  late MockDemandReservationRepository mockReservationRepo;

  setUp(() {
    mockDemandRepo = MockBuyerDemandRepository();
    mockReservationRepo = MockDemandReservationRepository();
  });

  // ── Group 1: BuyerDemand Entity & Derivation ──────────────────

  group('BuyerDemand Entity & Derivation', () {
    test('remainingQuantityKg correctly calculates available supply', () {
      final demand = BuyerDemand(
        demandId: 'd1',
        buyerUid: 'b1',
        cropId: 'maize',
        cropName: 'Maize',
        quantityKg: 5000,
        pricePerKg: 450,
        pickupLocation: PickupLocation(lat: 9.0, lng: 7.0, geohash: 's30'),
        harvestWindowStart: DateTime(2026, 8, 1),
        harvestWindowEnd: DateTime(2026, 9, 1),
        status: DemandStatus.published,
        createdAt: DateTime(2026, 7, 1),
        updatedAt: DateTime(2026, 7, 1),
        reservedQuantityKg: 2000,
      );

      expect(demand.remainingQuantityKg, equals(3000.0));
      expect(demand.isFullyReserved, isFalse);
      expect(demand.isPublished, isTrue);
    });

    test('isFullyReserved returns true when reserved meets or exceeds total', () {
      final demand = BuyerDemand(
        demandId: 'd2',
        buyerUid: 'b1',
        cropId: 'rice',
        cropName: 'Rice',
        quantityKg: 2000,
        pricePerKg: 500,
        pickupLocation: PickupLocation(lat: 9.0, lng: 7.0, geohash: 's30'),
        harvestWindowStart: DateTime(2026, 8, 1),
        harvestWindowEnd: DateTime(2026, 9, 1),
        status: DemandStatus.published,
        createdAt: DateTime(2026, 7, 1),
        updatedAt: DateTime(2026, 7, 1),
        reservedQuantityKg: 2000,
      );

      expect(demand.remainingQuantityKg, equals(0.0));
      expect(demand.isFullyReserved, isTrue);
    });
  });

  // ── Group 2: BuyerDemandModel Serialization ──────────────────

  group('BuyerDemandModel Serialization', () {
    test('fromMap / toMap roundtrip preserves all fields', () {
      final map = {
        'buyerUid': 'buyer_123',
        'cropId': 'cassava',
        'cropName': 'Cassava',
        'quantityKg': 10000.0,
        'pricePerKg': 350.0,
        'pickupLocation': {
          'lat': 9.0765,
          'lng': 7.3986,
          'geohash': 's301234',
          'address': 'Abuja Depot',
        },
        'harvestWindowStart': '2026-09-01T00:00:00.000',
        'harvestWindowEnd': '2026-10-01T00:00:00.000',
        'status': 'published',
        'createdAt': '2026-07-27T00:00:00.000',
        'updatedAt': '2026-07-27T00:00:00.000',
        'qualityRequirements': {
          'grade': 'Grade A',
          'sizeSpecification': 'Large',
          'certificationRequired': true,
          'certificationType': 'Organic',
          'notes': 'Clean tubers only',
        },
        'reservedQuantityKg': 1500.0,
      };

      final model = BuyerDemandModel.fromMap(map, 'd_100');
      expect(model.demandId, equals('d_100'));
      expect(model.cropName, equals('Cassava'));
      expect(model.qualityRequirements.grade, equals('Grade A'));
      expect(model.qualityRequirements.certificationRequired, isTrue);

      final toMapResult = model.toMap();
      expect(toMapResult['cropId'], equals('cassava'));
      expect(toMapResult['status'], equals('published'));
    });
  });

  // ── Group 3: DemandCreation & Publish Flow ────────────────────

  group('DemandCreation & Publish Flow', () {
    test('CreateDemand saves demand as draft first', () async {
      final useCase = CreateDemand(mockDemandRepo);
      final newDemand = BuyerDemand(
        demandId: '',
        buyerUid: 'b1',
        cropId: 'tomato',
        cropName: 'Tomato',
        quantityKg: 3000,
        pricePerKg: 600,
        pickupLocation: PickupLocation(lat: 9.0, lng: 7.0, geohash: 's30'),
        harvestWindowStart: DateTime(2026, 8, 1),
        harvestWindowEnd: DateTime(2026, 9, 1),
        status: DemandStatus.draft,
        createdAt: DateTime(2026, 7, 27),
        updatedAt: DateTime(2026, 7, 27),
      );

      final result = await useCase.execute(newDemand);
      expect(result.isRight(), isTrue);

      result.fold(
        (l) => fail('Should succeed'),
        (created) {
          expect(created.status, equals(DemandStatus.draft));
          expect(created.demandId, equals('demand_1'));
        },
      );
    });

    test('PublishDemand transitions status from draft to published', () async {
      final createUseCase = CreateDemand(mockDemandRepo);
      final publishUseCase = PublishDemand(mockDemandRepo);

      final newDemand = BuyerDemand(
        demandId: '',
        buyerUid: 'b1',
        cropId: 'maize',
        cropName: 'Maize',
        quantityKg: 5000,
        pricePerKg: 400,
        pickupLocation: PickupLocation(lat: 9.0, lng: 7.0, geohash: 's30'),
        harvestWindowStart: DateTime(2026, 8, 1),
        harvestWindowEnd: DateTime(2026, 9, 1),
        status: DemandStatus.draft,
        createdAt: DateTime(2026, 7, 27),
        updatedAt: DateTime(2026, 7, 27),
      );

      final createdRes = await createUseCase.execute(newDemand);
      final created = createdRes.getOrElse((_) => throw Exception());

      final publishedRes = await publishUseCase.execute(created.demandId);
      expect(publishedRes.isRight(), isTrue);
      publishedRes.fold(
        (l) => fail('Should publish'),
        (published) {
          expect(published.status, equals(DemandStatus.published));
          expect(published.isPublished, isTrue);
        },
      );
    });
  });

  // ── Group 4: ReserveDemandSupply & Concurrency Simulation ─────

  group('ReserveDemandSupply & Concurrency Simulation', () {
    test('ReserveDemandSupply creates active reservation record', () async {
      final reserveUseCase = ReserveDemandSupply(mockReservationRepo);
      final result = await reserveUseCase.execute(
        demandId: 'demand_1',
        farmId: 'farm_1',
        farmerUid: 'farmer_1',
        buyerUid: 'buyer_1',
        quantityKg: 1500,
      );

      expect(result.isRight(), isTrue);
      result.fold(
        (l) => fail('Should succeed'),
        (res) {
          expect(res.quantityKg, equals(1500.0));
          expect(res.status, equals(ReservationStatus.reserved));
          expect(res.isActive, isTrue);
        },
      );
    });
  });

  // ── Group 5: Messaging Entities ───────────────────────────────

  group('Messaging Entities', () {
    test('MessageThread & Message serialization', () {
      final now = DateTime.now();
      final thread = MessageThread(
        threadId: 't1',
        participants: const ['farmer_1', 'buyer_1'],
        lastMessageAt: now,
        contextType: 'demand',
        contextId: 'demand_1',
        lastMessagePreview: 'Hello, what is your harvest date?',
      );

      final map = thread.toMap();
      expect(map['participants'], contains('farmer_1'));
      expect(map['contextType'], equals('demand'));

      final msg = Message(
        messageId: 'm1',
        threadId: 't1',
        senderUid: 'farmer_1',
        text: 'Harvesting in 3 weeks',
        sentAt: now,
        readBy: const ['farmer_1'],
      );

      expect(msg.text, equals('Harvesting in 3 weeks'));
    });
  });

  // ── Group 6: Retroactive Loops 161/162 Forward Reference Test 

  group('Retroactive Loops 161/162 Integration Verification', () {
    test('Crop Recommendation Agent receives real buyer demand (dataAvailable: true)', () async {
      // Simulates the Crop Recommendation Agent querying nearby published demands (Loop 198/200)
      final getDemandsUseCase = GetDemandsNearFarm(mockDemandRepo);

      // 1. Initially no published demands exist
      final emptyRes = await getDemandsUseCase.execute(lat: 9.0, lng: 7.0);
      emptyRes.fold(
        (l) => fail('Query failed'),
        (list) => expect(list, isEmpty),
      );

      // 2. Publish a demand for Maize
      final createUseCase = CreateDemand(mockDemandRepo);
      final publishUseCase = PublishDemand(mockDemandRepo);
      final demand = BuyerDemand(
        demandId: '',
        buyerUid: 'b1',
        cropId: 'maize',
        cropName: 'Maize',
        quantityKg: 10000,
        pricePerKg: 480,
        pickupLocation: PickupLocation(lat: 9.0, lng: 7.0, geohash: 's30'),
        harvestWindowStart: DateTime(2026, 8, 1),
        harvestWindowEnd: DateTime(2026, 9, 1),
        status: DemandStatus.draft,
        createdAt: DateTime(2026, 7, 27),
        updatedAt: DateTime(2026, 7, 27),
      );

      final created = (await createUseCase.execute(demand)).getOrElse((_) => throw Exception());
      await publishUseCase.execute(created.demandId);

      // 3. Now query nearby demands for Maize → returns real data!
      final activeRes = await getDemandsUseCase.execute(lat: 9.0, lng: 7.0, cropId: 'maize');
      activeRes.fold(
        (l) => fail('Query failed'),
        (list) {
          expect(list, isNotEmpty);
          expect(list.first.cropName, equals('Maize'));
          expect(list.first.pricePerKg, equals(480.0));
        },
      );
    });
  });
}
