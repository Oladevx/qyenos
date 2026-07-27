// QYENOS — Use Case: GetReservationsForFarmer
// Loop 202: Fetches all reservations created by a specific farmer.

import 'package:fpdart/fpdart.dart';
import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/features/market_demand/domain/entities/demand_reservation.dart';
import 'package:qyenos/features/market_demand/domain/repositories/demand_reservation_repository.dart';

class GetReservationsForFarmer {
  const GetReservationsForFarmer(this._repository);

  final DemandReservationRepository _repository;

  Future<Either<Failure, List<DemandReservation>>> execute(String farmerUid) {
    return _repository.getReservationsForFarmer(farmerUid);
  }
}
