// QYENOS — Use Case: Get Calendar
// Loop 176: Fetch a single PlantingCalendar by farmId + calendarId.

import 'package:fpdart/fpdart.dart';
import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/features/planting_calendar/domain/entities/planting_calendar.dart';
import 'package:qyenos/features/planting_calendar/domain/repositories/planting_calendar_repository.dart';

class GetCalendar {
  const GetCalendar(this._repository);

  final PlantingCalendarRepository _repository;

  Future<Either<Failure, PlantingCalendar>> execute(
    String farmId,
    String calendarId,
  ) =>
      _repository.getCalendar(farmId, calendarId);
}
