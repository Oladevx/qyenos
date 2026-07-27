// QYENOS — Use Case: Get Active Calendars
// Loop 176: Fetch all active PlantingCalendars for a farm (multi-crop support).

import 'package:fpdart/fpdart.dart';
import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/features/planting_calendar/domain/entities/planting_calendar.dart';
import 'package:qyenos/features/planting_calendar/domain/repositories/planting_calendar_repository.dart';

class GetActiveCalendars {
  const GetActiveCalendars(this._repository);

  final PlantingCalendarRepository _repository;

  Future<Either<Failure, List<PlantingCalendar>>> execute(String farmId) =>
      _repository.getActiveCalendars(farmId);
}
