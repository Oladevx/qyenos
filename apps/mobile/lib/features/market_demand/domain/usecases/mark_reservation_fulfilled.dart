// QYENOS — Use Case: MarkReservationFulfilled
// Loop 218: Marks a reservation as fulfilled and triggers trust score updates.

import 'package:fpdart/fpdart.dart';
import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/features/market_demand/domain/repositories/demand_reservation_repository.dart';

class MarkReservationFulfilled {
  const MarkReservationFulfilled(this._repository);

  final DemandReservationRepository _repository;

  Future<Either<Failure, Unit>> execute(String reservationId) {
    return _repository.markReservationFulfilled(reservationId);
  }
}
