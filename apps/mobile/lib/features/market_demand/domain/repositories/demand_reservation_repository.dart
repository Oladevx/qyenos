// QYENOS — Demand Reservation Repository Interface
// Loop 202: Abstract contracts for reservation operations.

import 'package:fpdart/fpdart.dart';
import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/features/market_demand/domain/entities/demand_reservation.dart';

abstract class DemandReservationRepository {
  Future<Either<Failure, DemandReservation>> reserveDemandSupply({
    required String demandId,
    required String farmId,
    required String farmerUid,
    required String buyerUid,
    required double quantityKg,
  });

  Future<Either<Failure, DemandReservation>> getReservation(String reservationId);
  Future<Either<Failure, List<DemandReservation>>> getReservationsForFarmer(String farmerUid);
  Future<Either<Failure, List<DemandReservation>>> getReservationsForDemand(String demandId);
  Future<Either<Failure, Unit>> cancelReservation(String reservationId);
  Future<Either<Failure, Unit>> markReservationFulfilled(String reservationId);
}
