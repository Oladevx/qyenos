// QYENOS — Planting Calendar Riverpod Providers
// Loop 178: State management for planting calendar screens.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qyenos/features/planting_calendar/data/repositories/firestore_planting_calendar_repository.dart';
import 'package:qyenos/features/planting_calendar/domain/entities/planting_calendar.dart';
import 'package:qyenos/features/planting_calendar/domain/repositories/planting_calendar_repository.dart';
import 'package:qyenos/features/planting_calendar/domain/usecases/generate_calendar.dart';
import 'package:qyenos/features/planting_calendar/domain/usecases/get_active_calendars.dart';
import 'package:qyenos/features/planting_calendar/domain/usecases/get_calendar.dart';
import 'package:qyenos/features/planting_calendar/domain/usecases/reschedule_calendar.dart';

final plantingCalendarRepositoryProvider =
    Provider<PlantingCalendarRepository>((ref) {
  return FirestorePlantingCalendarRepository();
});

final getActiveCalendarsUseCaseProvider = Provider<GetActiveCalendars>((ref) {
  return GetActiveCalendars(ref.watch(plantingCalendarRepositoryProvider));
});

final getCalendarUseCaseProvider = Provider<GetCalendar>((ref) {
  return GetCalendar(ref.watch(plantingCalendarRepositoryProvider));
});

final generateCalendarUseCaseProvider = Provider<GenerateCalendar>((ref) {
  return GenerateCalendar(ref.watch(plantingCalendarRepositoryProvider));
});

final rescheduleCalendarUseCaseProvider = Provider<RescheduleCalendar>((ref) {
  return RescheduleCalendar(ref.watch(plantingCalendarRepositoryProvider));
});

/// All active calendars for a farm — multi-crop aware.
final activeCalendarsProvider =
    FutureProvider.family<List<PlantingCalendar>, String>((ref, farmId) async {
  if (farmId.isEmpty) return [];
  final useCase = ref.watch(getActiveCalendarsUseCaseProvider);
  final result = await useCase.execute(farmId);
  return result.fold((f) => [], (calendars) => calendars);
});

/// Single calendar by (farmId, calendarId).
final calendarProvider = FutureProvider.family<PlantingCalendar?,
    ({String farmId, String calendarId})>((ref, ids) async {
  if (ids.farmId.isEmpty || ids.calendarId.isEmpty) return null;
  final useCase = ref.watch(getCalendarUseCaseProvider);
  final result = await useCase.execute(ids.farmId, ids.calendarId);
  return result.fold((f) => null, (cal) => cal);
});
