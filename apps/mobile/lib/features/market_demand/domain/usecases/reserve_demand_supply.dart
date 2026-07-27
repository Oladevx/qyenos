// QYENOS — Use Case: ReserveDemandSupply
// Loop 201: Farmers commit supply capacity against an open buyer demand.

import 'package:fpdart/fpdart.dart';
import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/features/market_demand/domain/entities/demand_reservation.dart';
import 'package:qyenos/features/market_demand/domain/repositories/demand_reservation_repository.dart';

class ReserveDemandSupply {
  const ReserveDemandSupply(this._repository);

  final DemandReservationRepository _repository;

  Future<Either<Failure, DemandReservation>> execute({
    required String demandId,
    required String farmId,
    required String farmerUid,
    required String buyerUid,
    required double quantityKg,
  }) {
    return _repository.reserveDemandSupply(
      demandId: demandId,
      farmId: farmId,
      farmerUid: farmerUid,
      buyerUid: buyerUid,
      quantityKg: quantityKg,
    );
  }
}
