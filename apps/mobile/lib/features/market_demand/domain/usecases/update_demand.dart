// QYENOS — Use Case: UpdateDemand
// Loop 208: Updates demand fields adhering to tiered editability rules.

import 'package:fpdart/fpdart.dart';
import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/features/market_demand/domain/entities/buyer_demand.dart';
import 'package:qyenos/features/market_demand/domain/repositories/buyer_demand_repository.dart';

class UpdateDemand {
  const UpdateDemand(this._repository);

  final BuyerDemandRepository _repository;

  Future<Either<Failure, BuyerDemand>> execute(BuyerDemand demand) {
    return _repository.updateDemand(demand);
  }
}
