// QYENOS — Crop Recommendation State Providers
// Riverpod providers for crop recommendation feature.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qyenos/features/crop_recommendation/data/repositories/firestore_crop_recommendation_repository.dart';
import 'package:qyenos/features/crop_recommendation/domain/entities/crop_recommendation_generation.dart';
import 'package:qyenos/features/crop_recommendation/domain/repositories/crop_recommendation_repository.dart';
import 'package:qyenos/features/crop_recommendation/domain/usecases/get_latest_recommendation.dart';
import 'package:qyenos/features/crop_recommendation/domain/usecases/invoke_recommendation.dart';

final cropRecommendationRepositoryProvider =
    Provider<CropRecommendationRepository>((ref) {
  return FirestoreCropRecommendationRepository();
});

final getLatestRecommendationUseCaseProvider =
    Provider<GetLatestRecommendation>((ref) {
  return GetLatestRecommendation(
    ref.watch(cropRecommendationRepositoryProvider),
  );
});

final invokeRecommendationUseCaseProvider =
    Provider<InvokeRecommendation>((ref) {
  return InvokeRecommendation(
    ref.watch(cropRecommendationRepositoryProvider),
  );
});

final latestRecommendationProvider = FutureProvider.family
    .autoDispose<CropRecommendationGeneration?, String>((ref, farmId) async {
  if (farmId.isEmpty) return null;
  final useCase = ref.watch(getLatestRecommendationUseCaseProvider);
  final result = await useCase.execute(farmId);
  return result.fold(
    (failure) => null, // Empty initial state if none exists yet
    (generation) => generation,
  );
});
