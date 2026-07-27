// QYENOS — Crop Domain Use Cases: GetAllCrops
// Loop 146: UseCase for retrieving all crops from reference database.

import 'package:fpdart/fpdart.dart';
import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/core/architecture/use_case.dart';
import 'package:qyenos/features/crop/domain/entities/crop.dart';
import 'package:qyenos/features/crop/domain/repositories/crop_repository.dart';

class GetAllCrops extends UseCase<List<Crop>, NoParams> {
  const GetAllCrops(this._repository);

  final CropRepository _repository;

  @override
  Future<Either<Failure, List<Crop>>> execute(NoParams params) {
    return _repository.getAllCrops();
  }
}
