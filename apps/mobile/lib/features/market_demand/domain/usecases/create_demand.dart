// QYENOS — Use Case: CreateDemand
// Loop 196 & 197: Creates a draft buyer demand.

import 'package:fpdart/fpdart.dart';
import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/features/market_demand/domain/entities/buyer_demand.dart';
import 'package:qyenos/features/market_demand/domain/repositories/buyer_demand_repository.dart';

class CreateDemand {
  const CreateDemand(this._repository);

  final BuyerDemandRepository _repository;

  Future<Either<Failure, BuyerDemand>> execute(BuyerDemand demand) {
    return _repository.createDemand(demand);
  }
}
