// QYENOS — Crop Recommendation Use Cases: GetLatestRecommendation
// Loop 154: UseCase for retrieving the latest persisted crop recommendation.

import 'package:fpdart/fpdart.dart';
import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/core/architecture/use_case.dart';
import 'package:qyenos/features/crop_recommendation/domain/entities/crop_recommendation_generation.dart';
import 'package:qyenos/features/crop_recommendation/domain/repositories/crop_recommendation_repository.dart';

class GetLatestRecommendation
    extends UseCase<CropRecommendationGeneration, String> {
  const GetLatestRecommendation(this._repository);

  final CropRecommendationRepository _repository;

  @override
  Future<Either<Failure, CropRecommendationGeneration>> execute(String farmId) {
    return _repository.getLatestRecommendation(farmId);
  }
}
