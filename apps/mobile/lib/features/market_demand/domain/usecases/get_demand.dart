// QYENOS — Use Case: GetDemand
// Loop 196: Fetches a single demand by ID.

import 'package:fpdart/fpdart.dart';
import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/features/market_demand/domain/entities/buyer_demand.dart';
import 'package:qyenos/features/market_demand/domain/repositories/buyer_demand_repository.dart';

class GetDemand {
  const GetDemand(this._repository);

  final BuyerDemandRepository _repository;

  Future<Either<Failure, BuyerDemand>> execute(String demandId) {
    return _repository.getDemand(demandId);
  }
}
