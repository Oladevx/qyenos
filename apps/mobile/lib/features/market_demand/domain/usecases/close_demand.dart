// QYENOS — Use Case: CloseDemand
// Loop 208: Early buyer-initiated demand closure.

import 'package:fpdart/fpdart.dart';
import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/features/market_demand/domain/repositories/buyer_demand_repository.dart';

class CloseDemand {
  const CloseDemand(this._repository);

  final BuyerDemandRepository _repository;

  Future<Either<Failure, Unit>> execute(String demandId) {
    return _repository.closeDemand(demandId);
  }
}
