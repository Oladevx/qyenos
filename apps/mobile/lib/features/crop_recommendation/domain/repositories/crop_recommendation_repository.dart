// QYENOS — Crop Recommendation Domain Repositories: CropRecommendationRepository
// Loop 154: Abstract repository contract for crop recommendation generations.

import 'package:fpdart/fpdart.dart';
import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/features/crop_recommendation/domain/entities/crop_recommendation_generation.dart';

abstract class CropRecommendationRepository {
  Future<Either<Failure, CropRecommendationGeneration>> getLatestRecommendation(
    String farmId,
  );
  Future<Either<Failure, List<CropRecommendationGeneration>>>
      getRecommendationHistory(String farmId);
  Future<Either<Failure, CropRecommendationGeneration>> invokeRecommendation(
    String farmId,
  );
}
