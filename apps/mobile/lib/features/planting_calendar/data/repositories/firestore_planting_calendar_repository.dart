// QYENOS — Firestore Planting Calendar Repository
// Loop 176: Concrete implementation using Firestore.
// Loop 177: generateCalendar produces deterministic tasks from reference data
//           (stubbed client-side, mirroring Batch 8's invokeRecommendation pattern).
// Loop 180: updateTaskCompletion with completedAt timestamp.
// Loop 182: rescheduleCalendar preserves completed task history.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fpdart/fpdart.dart';
import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/features/planting_calendar/data/models/planting_calendar_model.dart';
import 'package:qyenos/features/planting_calendar/domain/entities/planting_calendar.dart';
import 'package:qyenos/features/planting_calendar/domain/repositories/planting_calendar_repository.dart';

class FirestorePlantingCalendarRepository
    implements PlantingCalendarRepository {
  FirestorePlantingCalendarRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _calendarsRef(String farmId) =>
      _firestore
          .collection('plantingCalendars')
          .doc(farmId)
          .collection('calendars');

  @override
  Future<Either<Failure, PlantingCalendar>> getCalendar(
    String farmId,
    String calendarId,
  ) async {
    try {
      final doc = await _calendarsRef(farmId).doc(calendarId).get();
      if (!doc.exists || doc.data() == null) {
        return const Left(NotFoundFailure('Calendar not found'));
      }
      return Right(PlantingCalendarModel.fromMap(doc.data()!, farmId, doc.id));
    } catch (e) {
      return Left(UnexpectedFailure('Failed to fetch calendar: $e'));
    }
  }

  @override
  Future<Either<Failure, List<PlantingCalendar>>> getActiveCalendars(
    String farmId,
  ) async {
    try {
      final snapshot = await _calendarsRef(farmId)
          .where('status', isEqualTo: 'active')
          .orderBy('generatedAt', descending: true)
          .get();

      final calendars = snapshot.docs
          .map(
            (doc) => PlantingCalendarModel.fromMap(doc.data(), farmId, doc.id),
          )
          .toList();

      return Right(calendars);
    } catch (e) {
      return Left(UnexpectedFailure('Failed to fetch active calendars: $e'));
    }
  }

  @override
  Future<Either<Failure, PlantingCalendar>> generateCalendar(
    String farmId,
    String cropId,
    String cropName,
    DateTime startDate,
  ) async {
    try {
      final calendarId = _calendarsRef(farmId).doc().id;

      // Deterministic stub task generation (Loop 177 client-side fallback).
      // Production: delegates to generatePlantingCalendar Cloud Function.
      final stages = [
        ('Land Preparation', 'Prepare land and clear weeds', 0),
        ('Seed/Input Procurement', 'Source certified seeds and fertilizers', 7),
        ('Planting', 'Plant seeds at recommended depth and spacing', 14),
        ('First Weeding', 'Remove competing weeds around young plants', 28),
        ('Fertilizer Application', 'Apply basal fertilizer per agronomic rate', 35),
        ('Pest & Disease Scouting', 'Inspect crops and treat if needed', 49),
        ('Top Dressing', 'Apply top-dressing nitrogen fertilizer', 56),
        ('Second Weeding', 'Final weed control before canopy closure', 63),
        ('Harvest Preparation', 'Prepare storage and harvest equipment', 90),
        ('Harvest', 'Harvest at optimal maturity for maximum yield', 100),
      ];

      final tasks = stages.asMap().entries.map((entry) {
        final (title, description, dayOffset) = entry.value;
        // Year-wrap safe: DateTime arithmetic handles Dec→Jan correctly.
        final dueDate = startDate.add(Duration(days: dayOffset));
        return PlantingCalendarTask(
          taskId: '${calendarId}_task_${entry.key}',
          title: title,
          description: description,
          dueDate: dueDate,
          stage: title,
          stageOrder: entry.key,
          completed: false,
          stageTips: const [],
        );
      }).toList();

      final calendar = PlantingCalendar(
        calendarId: calendarId,
        farmId: farmId,
        cropId: cropId,
        cropName: cropName,
        startDate: startDate,
        originalStartDate: startDate,
        status: PlantingCalendarStatus.active,
        season: '${startDate.year} Season',
        generatedAt: DateTime.now(),
        tasks: tasks,
      );

      await _calendarsRef(farmId)
          .doc(calendarId)
          .set(calendar.toMap(), SetOptions(merge: true));

      return Right(calendar);
    } catch (e) {
      return Left(ServerFailure('Failed to generate calendar: $e'));
    }
  }

  @override
  Future<Either<Failure, PlantingCalendar>> rescheduleCalendar(
    String farmId,
    String calendarId,
    DateTime newStartDate,
  ) async {
    try {
      final result = await getCalendar(farmId, calendarId);
      return result.fold(
        Left.new,
        (existing) async {
          // Recompute incomplete task dates; preserve completed task dates.
          final updatedTasks = existing.tasks.map((task) {
            if (task.completed) return task; // preserve completed tasks as-is
            final newDueDate = newStartDate.add(
              Duration(days: task.stageOrder * 7),
            );
            return task.copyWith(dueDate: newDueDate);
          }).toList();

          final updated = existing.copyWith(
            startDate: newStartDate,
            // originalStartDate is NEVER updated after first generation
            tasks: updatedTasks,
          );

          await _calendarsRef(farmId)
              .doc(calendarId)
              .set(updated.toMap(), SetOptions(merge: true));

          return Right(updated);
        },
      );
    } catch (e) {
      return Left(ServerFailure('Failed to reschedule calendar: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateTaskCompletion(
    String farmId,
    String calendarId,
    String taskId,
    bool completed,
  ) async {
    try {
      final result = await getCalendar(farmId, calendarId);
      return result.fold(
        Left.new,
        (existing) async {
          final updatedTasks = existing.tasks.map((task) {
            if (task.taskId != taskId) return task;
            return PlantingCalendarTask(
              taskId: task.taskId,
              title: task.title,
              dueDate: task.dueDate,
              stage: task.stage,
              stageOrder: task.stageOrder,
              completed: completed,
              description: task.description,
              completedAt: completed ? DateTime.now() : null,
              lastReminderSentAt: task.lastReminderSentAt,
              stageTips: task.stageTips,
            );
          }).toList();

          await _calendarsRef(farmId).doc(calendarId).set(
            {'tasks': updatedTasks.map((t) => t.toMap()).toList()},
            SetOptions(merge: true),
          );

          return const Right(unit);
        },
      );
    } catch (e) {
      return Left(UnexpectedFailure('Failed to update task: $e'));
    }
  }
}
