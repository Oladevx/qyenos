// QYENOS — Use Case: PublishDemand
// Loop 197: Transitions demand status from draft to published.

import 'package:fpdart/fpdart.dart';
import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/features/market_demand/domain/entities/buyer_demand.dart';
import 'package:qyenos/features/market_demand/domain/repositories/buyer_demand_repository.dart';

class PublishDemand {
  const PublishDemand(this._repository);

  final BuyerDemandRepository _repository;

  Future<Either<Failure, BuyerDemand>> execute(String demandId) {
    return _repository.publishDemand(demandId);
  }
}
