// QYENOS — Core Architecture: UseCase Base Class
// Every use case in the application implements this contract.
// Domain layer only — no Flutter, no Firebase imports.

import 'package:fpdart/fpdart.dart';

import 'package:qyenos/core/architecture/failure.dart';

/// Base class for all use cases that return a [Future].
///
/// [Result] is the success type.
/// [Params] is the input parameters type. Use [NoParams] when none are needed.
///
/// Usage:
/// ```dart
/// class GetCropRecommendationsUseCase
///     extends UseCase<List<CropRecommendation>, GetCropRecommendationsParams> {
///   @override
///   Future<Either<Failure, List<CropRecommendation>>> execute(
///       GetCropRecommendationsParams params) async { ... }
/// }
/// ```
abstract class UseCase<Result, Params> {
  const UseCase();

  Future<Either<Failure, Result>> execute(Params params);
}

/// Base class for stream-returning use cases.
abstract class StreamUseCase<Result, Params> {
  const StreamUseCase();

  Stream<Either<Failure, Result>> execute(Params params);
}

/// Use this as the Params type for use cases that require no input parameters.
final class NoParams {
  const NoParams();
}
