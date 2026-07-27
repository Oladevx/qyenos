// QYENOS — Use Case: Reschedule Calendar
// Loop 182: Shift a calendar's start date, recomputing incomplete task dates
// while preserving completion history.

import 'package:fpdart/fpdart.dart';
import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/features/planting_calendar/domain/entities/planting_calendar.dart';
import 'package:qyenos/features/planting_calendar/domain/repositories/planting_calendar_repository.dart';

class RescheduleCalendar {
  const RescheduleCalendar(this._repository);

  final PlantingCalendarRepository _repository;

  Future<Either<Failure, PlantingCalendar>> execute(
    String farmId,
    String calendarId,
    DateTime newStartDate,
  ) =>
      _repository.rescheduleCalendar(farmId, calendarId, newStartDate);
}
