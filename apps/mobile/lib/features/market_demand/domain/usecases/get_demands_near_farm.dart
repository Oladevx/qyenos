// QYENOS — Use Case: GetDemandsNearFarm
// Loop 198 & 200: Fetches published demands near farm coordinates.

import 'package:fpdart/fpdart.dart';
import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/features/market_demand/domain/entities/buyer_demand.dart';
import 'package:qyenos/features/market_demand/domain/repositories/buyer_demand_repository.dart';

class GetDemandsNearFarm {
  const GetDemandsNearFarm(this._repository);

  final BuyerDemandRepository _repository;

  Future<Either<Failure, List<BuyerDemand>>> execute({
    required double lat,
    required double lng,
    double radiusKm = 50.0,
    String? cropId,
    double? minPrice,
    String? sortOption,
  }) {
    return _repository.getDemandsNearFarm(
      lat: lat,
      lng: lng,
      radiusKm: radiusKm,
      cropId: cropId,
      minPrice: minPrice,
      sortOption: sortOption,
    );
  }
}
