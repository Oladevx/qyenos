// QYENOS — Planting Calendar Domain Entities
// Loop 176: Core data model for the "When should I plant?" feature pillar.
// Deliberately decoupled from cropRecommendations — a farmer may choose any crop.

class PlantingCalendarTask {
  const PlantingCalendarTask({
    required this.taskId,
    required this.title,
    required this.dueDate,
    required this.stage,
    required this.stageOrder,
    required this.completed,
    this.description,
    this.completedAt,
    this.lastReminderSentAt,
    this.stageTips = const [],
  });

  factory PlantingCalendarTask.fromMap(Map<String, dynamic> map) {
    return PlantingCalendarTask(
      taskId: map['taskId'] as String? ?? '',
      title: map['title'] as String? ?? 'Farming Task',
      dueDate: DateTime.tryParse(map['dueDate'] as String? ?? '') ??
          DateTime.now(),
      stage: map['stage'] as String? ?? 'General',
      stageOrder: (map['stageOrder'] as num?)?.toInt() ?? 0,
      completed: map['completed'] as bool? ?? false,
      description: map['description'] as String?,
      completedAt: map['completedAt'] != null
          ? DateTime.tryParse(map['completedAt'] as String)
          : null,
      lastReminderSentAt: map['lastReminderSentAt'] != null
          ? DateTime.tryParse(map['lastReminderSentAt'] as String)
          : null,
      stageTips: (map['stageTips'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }

  final String taskId;
  final String title;
  final DateTime dueDate;
  final String stage;
  final int stageOrder;
  final bool completed;
  final String? description;
  final DateTime? completedAt;
  final DateTime? lastReminderSentAt;
  final List<String> stageTips;

  /// Client-side derived status — not stored in Firestore.
  PlantingTaskStatus get status {
    if (completed) return PlantingTaskStatus.completed;
    if (dueDate.isBefore(DateTime.now())) return PlantingTaskStatus.overdue;
    return PlantingTaskStatus.upcoming;
  }

  Map<String, dynamic> toMap() {
    return {
      'taskId': taskId,
      'title': title,
      'dueDate': dueDate.toIso8601String(),
      'stage': stage,
      'stageOrder': stageOrder,
      'completed': completed,
      if (description != null) 'description': description,
      if (completedAt != null) 'completedAt': completedAt!.toIso8601String(),
      if (lastReminderSentAt != null)
        'lastReminderSentAt': lastReminderSentAt!.toIso8601String(),
      'stageTips': stageTips,
    };
  }

  PlantingCalendarTask copyWith({
    String? taskId,
    String? title,
    DateTime? dueDate,
    String? stage,
    int? stageOrder,
    bool? completed,
    String? description,
    DateTime? completedAt,
    DateTime? lastReminderSentAt,
    List<String>? stageTips,
  }) {
    return PlantingCalendarTask(
      taskId: taskId ?? this.taskId,
      title: title ?? this.title,
      dueDate: dueDate ?? this.dueDate,
      stage: stage ?? this.stage,
      stageOrder: stageOrder ?? this.stageOrder,
      completed: completed ?? this.completed,
      description: description ?? this.description,
      completedAt: completedAt ?? this.completedAt,
      lastReminderSentAt: lastReminderSentAt ?? this.lastReminderSentAt,
      stageTips: stageTips ?? this.stageTips,
    );
  }
}

enum PlantingTaskStatus { completed, upcoming, overdue }

// ── Calendar Status ─────────────────────────────────────────────

enum PlantingCalendarStatus { active, completed, abandoned }

// ── PlantingCalendar Entity ─────────────────────────────────────

class PlantingCalendar {
  const PlantingCalendar({
    required this.calendarId,
    required this.farmId,
    required this.cropId,
    required this.cropName,
    required this.startDate,
    required this.originalStartDate,
    required this.status,
    required this.season,
    required this.generatedAt,
    required this.tasks,
  });

  factory PlantingCalendar.fromMap(
    Map<String, dynamic> map,
    String farmId,
    String calendarId,
  ) {
    final rawStatus = map['status'] as String? ?? 'active';
    final status = PlantingCalendarStatus.values.firstWhere(
      (s) => s.name == rawStatus,
      orElse: () => PlantingCalendarStatus.active,
    );

    final rawTasks = (map['tasks'] as List<dynamic>?) ?? [];
    final tasks = rawTasks
        .map(
          (t) => PlantingCalendarTask.fromMap(t as Map<String, dynamic>),
        )
        .toList()
      ..sort((a, b) => a.stageOrder.compareTo(b.stageOrder));

    return PlantingCalendar(
      calendarId: calendarId,
      farmId: farmId,
      cropId: map['cropId'] as String? ?? '',
      cropName: map['cropName'] as String? ?? 'Unknown Crop',
      startDate: DateTime.tryParse(map['startDate'] as String? ?? '') ??
          DateTime.now(),
      originalStartDate:
          DateTime.tryParse(map['originalStartDate'] as String? ?? '') ??
              DateTime.tryParse(map['startDate'] as String? ?? '') ??
              DateTime.now(),
      status: status,
      season: map['season'] as String? ?? '2026 Season',
      generatedAt: DateTime.tryParse(map['generatedAt'] as String? ?? '') ??
          DateTime.now(),
      tasks: tasks,
    );
  }

  final String calendarId;
  final String farmId;
  final String cropId;
  final String cropName;
  final DateTime startDate;
  final DateTime originalStartDate;
  final PlantingCalendarStatus status;
  final String season;
  final DateTime generatedAt;
  final List<PlantingCalendarTask> tasks;

  Map<String, dynamic> toMap() {
    return {
      'calendarId': calendarId,
      'farmId': farmId,
      'cropId': cropId,
      'cropName': cropName,
      'startDate': startDate.toIso8601String(),
      'originalStartDate': originalStartDate.toIso8601String(),
      'status': status.name,
      'season': season,
      'generatedAt': generatedAt.toIso8601String(),
      'tasks': tasks.map((t) => t.toMap()).toList(),
    };
  }

  PlantingCalendar copyWith({
    String? calendarId,
    String? farmId,
    String? cropId,
    String? cropName,
    DateTime? startDate,
    DateTime? originalStartDate,
    PlantingCalendarStatus? status,
    String? season,
    DateTime? generatedAt,
    List<PlantingCalendarTask>? tasks,
  }) {
    return PlantingCalendar(
      calendarId: calendarId ?? this.calendarId,
      farmId: farmId ?? this.farmId,
      cropId: cropId ?? this.cropId,
      cropName: cropName ?? this.cropName,
      startDate: startDate ?? this.startDate,
      originalStartDate: originalStartDate ?? this.originalStartDate,
      status: status ?? this.status,
      season: season ?? this.season,
      generatedAt: generatedAt ?? this.generatedAt,
      tasks: tasks ?? this.tasks,
    );
  }
}
