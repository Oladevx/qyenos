// QYENOS — Use Case: Generate Calendar
// Loop 177: Create a new PlantingCalendar for a chosen crop and start date.
// Decoupled from crop recommendations — any cropId is valid.

import 'package:fpdart/fpdart.dart';
import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/features/planting_calendar/domain/entities/planting_calendar.dart';
import 'package:qyenos/features/planting_calendar/domain/repositories/planting_calendar_repository.dart';

class GenerateCalendar {
  const GenerateCalendar(this._repository);

  final PlantingCalendarRepository _repository;

  Future<Either<Failure, PlantingCalendar>> execute(
    String farmId,
    String cropId,
    String cropName,
    DateTime startDate,
  ) =>
      _repository.generateCalendar(farmId, cropId, cropName, startDate);
}
