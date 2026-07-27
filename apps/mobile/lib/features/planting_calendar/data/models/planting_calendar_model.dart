// QYENOS — Planting Calendar Data Model
// Loop 176: Extends PlantingCalendar entity for Firestore data layer.

import 'package:qyenos/features/planting_calendar/domain/entities/planting_calendar.dart';

class PlantingCalendarModel extends PlantingCalendar {
  const PlantingCalendarModel({
    required super.calendarId,
    required super.farmId,
    required super.cropId,
    required super.cropName,
    required super.startDate,
    required super.originalStartDate,
    required super.status,
    required super.season,
    required super.generatedAt,
    required super.tasks,
  });

  factory PlantingCalendarModel.fromMap(
    Map<String, dynamic> map,
    String farmId,
    String calendarId,
  ) {
    final base = PlantingCalendar.fromMap(map, farmId, calendarId);
    return PlantingCalendarModel(
      calendarId: base.calendarId,
      farmId: base.farmId,
      cropId: base.cropId,
      cropName: base.cropName,
      startDate: base.startDate,
      originalStartDate: base.originalStartDate,
      status: base.status,
      season: base.season,
      generatedAt: base.generatedAt,
      tasks: base.tasks,
    );
  }

  factory PlantingCalendarModel.fromEntity(PlantingCalendar entity) {
    return PlantingCalendarModel(
      calendarId: entity.calendarId,
      farmId: entity.farmId,
      cropId: entity.cropId,
      cropName: entity.cropName,
      startDate: entity.startDate,
      originalStartDate: entity.originalStartDate,
      status: entity.status,
      season: entity.season,
      generatedAt: entity.generatedAt,
      tasks: entity.tasks,
    );
  }
}
