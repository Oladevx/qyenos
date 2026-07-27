// QYENOS — Planting Calendar Domain Repository (Abstract)
// Loop 176: Contract for all planting calendar data operations.

import 'package:fpdart/fpdart.dart';
import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/features/planting_calendar/domain/entities/planting_calendar.dart';

abstract class PlantingCalendarRepository {
  /// Fetch a specific calendar by ID.
  Future<Either<Failure, PlantingCalendar>> getCalendar(
    String farmId,
    String calendarId,
  );

  /// Fetch all ACTIVE calendars for a farm (supports multi-crop).
  Future<Either<Failure, List<PlantingCalendar>>> getActiveCalendars(
    String farmId,
  );

  /// Generate a new calendar for a crop + start date.
  /// Returns Left if crop reference data is unavailable.
  Future<Either<Failure, PlantingCalendar>> generateCalendar(
    String farmId,
    String cropId,
    String cropName,
    DateTime startDate,
  );

  /// Reschedule a calendar to a new start date.
  /// Preserves completion history for already-completed tasks.
  Future<Either<Failure, PlantingCalendar>> rescheduleCalendar(
    String farmId,
    String calendarId,
    DateTime newStartDate,
  );

  /// Toggle a single task's completion status.
  /// Sets completedAt when completing; nulls it when uncompleting.
  Future<Either<Failure, Unit>> updateTaskCompletion(
    String farmId,
    String calendarId,
    String taskId,
    bool completed,
  );
}
