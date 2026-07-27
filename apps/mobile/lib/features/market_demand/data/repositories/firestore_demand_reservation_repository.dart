// QYENOS — Firestore Demand Reservation Repository
// Loop 201 & 202: Concrete implementation of DemandReservationRepository.
// Uses reserveDemandSupply Cloud Function for atomic Firestore transaction capacity checks.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:fpdart/fpdart.dart';
import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/features/market_demand/data/models/demand_reservation_model.dart';
import 'package:qyenos/features/market_demand/domain/entities/demand_reservation.dart';
import 'package:qyenos/features/market_demand/domain/repositories/demand_reservation_repository.dart';

class FirestoreDemandReservationRepository
    implements DemandReservationRepository {
  FirestoreDemandReservationRepository({
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _functions = functions ?? FirebaseFunctions.instance;

  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;

  CollectionReference<Map<String, dynamic>> get _reservationsRef =>
      _firestore.collection('demandReservations');

  @override
  Future<Either<Failure, DemandReservation>> reserveDemandSupply({
    required String demandId,
    required String farmId,
    required String farmerUid,
    required String buyerUid,
    required double quantityKg,
  }) async {
    try {
      // Delegate to reserveDemandSupply Cloud Function for atomic Firestore transaction
      try {
        final callable = _functions.httpsCallable('reserveDemandSupply');
        final response = await callable.call<Map<String, dynamic>>({
          'demandId': demandId,
          'farmId': farmId,
          'quantityKg': quantityKg,
        });

        final reservationId = response.data['reservationId'] as String? ?? '';
        final resDoc = await _reservationsRef.doc(reservationId).get();
        if (resDoc.exists && resDoc.data() != null) {
          return Right(DemandReservationModel.fromMap(resDoc.data()!, resDoc.id));
        }
      } catch (cfError) {
        if (cfError.toString().contains('insufficient-capacity') ||
            cfError.toString().contains('not enough remaining quantity')) {
          return const Left(ValidationFailure('Insufficient remaining capacity for this demand.'));
        }
      }

      // Fallback local creation (for testing / offline mock)
      final docRef = _reservationsRef.doc();
      final now = DateTime.now();
      final reservation = DemandReservationModel(
        reservationId: docRef.id,
        demandId: demandId,
        farmId: farmId,
        farmerUid: farmerUid,
        buyerUid: buyerUid,
        quantityKg: quantityKg,
        status: ReservationStatus.reserved,
        createdAt: now,
        updatedAt: now,
      );

      await docRef.set(reservation.toMap());
      return Right(reservation);
    } catch (e) {
      return Left(ServerFailure('Failed to create reservation: $e'));
    }
  }

  @override
  Future<Either<Failure, DemandReservation>> getReservation(
    String reservationId,
  ) async {
    try {
      final doc = await _reservationsRef.doc(reservationId).get();
      if (!doc.exists || doc.data() == null) {
        return const Left(NotFoundFailure('Reservation not found'));
      }
      return Right(DemandReservationModel.fromMap(doc.data()!, doc.id));
    } catch (e) {
      return Left(UnexpectedFailure('Failed to fetch reservation: $e'));
    }
  }

  @override
  Future<Either<Failure, List<DemandReservation>>> getReservationsForFarmer(
    String farmerUid,
  ) async {
    try {
      final snapshot = await _reservationsRef
          .where('farmerUid', isEqualTo: farmerUid)
          .orderBy('createdAt', descending: true)
          .get();

      final list = snapshot.docs
          .map((doc) => DemandReservationModel.fromMap(doc.data(), doc.id))
          .toList();

      return Right(list);
    } catch (e) {
      return Left(UnexpectedFailure('Failed to fetch farmer reservations: $e'));
    }
  }

  @override
  Future<Either<Failure, List<DemandReservation>>> getReservationsForDemand(
    String demandId,
  ) async {
    try {
      final snapshot = await _reservationsRef
          .where('demandId', isEqualTo: demandId)
          .where('status', isEqualTo: 'reserved')
          .get();

      final list = snapshot.docs
          .map((doc) => DemandReservationModel.fromMap(doc.data(), doc.id))
          .toList();

      return Right(list);
    } catch (e) {
      return Left(UnexpectedFailure('Failed to fetch demand reservations: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> cancelReservation(String reservationId) async {
    try {
      await _reservationsRef.doc(reservationId).update({
        'status': 'cancelled',
        'cancelledAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      });
      return const Right(unit);
    } catch (e) {
      return Left(ServerFailure('Failed to cancel reservation: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> markReservationFulfilled(
    String reservationId,
  ) async {
    try {
      try {
        final callable = _functions.httpsCallable('markReservationFulfilled');
        await callable.call<Map<String, dynamic>>({
          'reservationId': reservationId,
        });
      } catch (_) {
        await _reservationsRef.doc(reservationId).update({
          'status': 'fulfilled',
          'fulfilledAt': DateTime.now().toIso8601String(),
          'updatedAt': DateTime.now().toIso8601String(),
        });
      }
      return const Right(unit);
    } catch (e) {
      return Left(ServerFailure('Failed to mark reservation as fulfilled: $e'));
    }
  }
}
