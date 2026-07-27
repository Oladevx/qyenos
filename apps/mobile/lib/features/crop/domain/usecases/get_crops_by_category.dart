// QYENOS — Crop Domain Use Cases: GetCropsByCategory
// Loop 146: UseCase for filtering crops by category.

import 'package:fpdart/fpdart.dart';
import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/core/architecture/use_case.dart';
import 'package:qyenos/features/crop/domain/entities/crop.dart';
import 'package:qyenos/features/crop/domain/repositories/crop_repository.dart';

class GetCropsByCategory extends UseCase<List<Crop>, String> {
  const GetCropsByCategory(this._repository);

  final CropRepository _repository;

  @override
  Future<Either<Failure, List<Crop>>> execute(String category) {
    return _repository.getCropsByCategory(category);
  }
}
