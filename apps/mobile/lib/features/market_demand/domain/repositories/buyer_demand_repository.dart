// QYENOS — Buyer Demand Repository Interface
// Loop 196: Abstract contracts for buyer demand operations.

import 'package:fpdart/fpdart.dart';
import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/features/market_demand/domain/entities/buyer_demand.dart';

abstract class BuyerDemandRepository {
  Future<Either<Failure, BuyerDemand>> createDemand(BuyerDemand demand);
  Future<Either<Failure, BuyerDemand>> getDemand(String demandId);
  Future<Either<Failure, List<BuyerDemand>>> getDemandsNearFarm({
    required double lat,
    required double lng,
    double radiusKm = 50.0,
    String? cropId,
    double? minPrice,
    String? sortOption,
  });
  Future<Either<Failure, BuyerDemand>> publishDemand(String demandId);
  Future<Either<Failure, BuyerDemand>> updateDemand(BuyerDemand demand);
  Future<Either<Failure, Unit>> closeDemand(String demandId);
}
