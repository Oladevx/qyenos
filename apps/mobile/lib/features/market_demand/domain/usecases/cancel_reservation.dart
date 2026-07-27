// QYENOS — Use Case: CancelReservation
// Loop 202: Cancels an active reservation and frees up capacity.

import 'package:fpdart/fpdart.dart';
import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/features/market_demand/domain/repositories/demand_reservation_repository.dart';

class CancelReservation {
  const CancelReservation(this._repository);

  final DemandReservationRepository _repository;

  Future<Either<Failure, Unit>> execute(String reservationId) {
    return _repository.cancelReservation(reservationId);
  }
}
