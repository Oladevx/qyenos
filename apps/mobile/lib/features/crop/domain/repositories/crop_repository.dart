// QYENOS — Crop Domain Repositories: CropRepository
// Loop 146: Abstract repository contract for crop reference data.

import 'package:fpdart/fpdart.dart';
import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/features/crop/domain/entities/crop.dart';

abstract class CropRepository {
  Future<Either<Failure, Crop>> getCropById(String cropId);
  Future<Either<Failure, List<Crop>>> getAllCrops();
  Future<Either<Failure, List<Crop>>> getCropsByCategory(String category);
}
