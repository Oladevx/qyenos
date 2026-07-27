// QYENOS — Planting Calendar Screen
// Loops 178, 180, 186, 187: Main calendar view with timeline/grid toggle,
// multi-crop filter tabs, task completion, and export/share actions.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/planting_calendar/domain/entities/planting_calendar.dart';
import 'package:qyenos/features/planting_calendar/presentation/providers/planting_calendar_providers.dart';
import 'package:qyenos/features/planting_calendar/presentation/widgets/calendar_grid_view.dart';
import 'package:qyenos/features/planting_calendar/presentation/widgets/crop_filter_tabs.dart';
import 'package:qyenos/features/planting_calendar/presentation/widgets/timeline_view.dart';
import 'package:share_plus/share_plus.dart';

enum _CalendarViewMode { timeline, grid }

class PlantingCalendarScreen extends ConsumerStatefulWidget {
  const PlantingCalendarScreen({super.key, required this.farmId});

  final String farmId;

  @override
  ConsumerState<PlantingCalendarScreen> createState() =>
      _PlantingCalendarScreenState();
}

class _PlantingCalendarScreenState
    extends ConsumerState<PlantingCalendarScreen> {
  _CalendarViewMode _viewMode = _CalendarViewMode.timeline;
  int _selectedCalendarIndex = 0;

  static const _viewPrefKey = 'planting_view_pref';

  @override
  void initState() {
    super.initState();
    _loadViewPref();
    if (kDebugMode) {
      debugPrint('📊 Analytics: planting_calendar_viewed');
    }
  }

  void _loadViewPref() {
    final box = Hive.box<String>('settings');
    final saved = box.get(_viewPrefKey);
    if (saved == _CalendarViewMode.grid.name) {
      setState(() => _viewMode = _CalendarViewMode.grid);
    }
  }

  void _toggleView() {
    final newMode = _viewMode == _CalendarViewMode.timeline
        ? _CalendarViewMode.grid
        : _CalendarViewMode.timeline;
    setState(() => _viewMode = newMode);
    Hive.box<String>('settings').put(_viewPrefKey, newMode.name);
    if (kDebugMode) {
      debugPrint(
        '📊 Analytics: planting_calendar_view_toggled → ${newMode.name}',
      );
    }
  }

  Future<void> _handleTaskToggle(
    PlantingCalendar calendar,
    PlantingCalendarTask task,
    bool completed,
  ) async {
    final repo = ref.read(plantingCalendarRepositoryProvider);
    await repo.updateTaskCompletion(
      widget.farmId,
      calendar.calendarId,
      task.taskId,
      completed,
    );
    ref.invalidate(activeCalendarsProvider(widget.farmId));
    if (kDebugMode) {
      debugPrint(
        '📊 Analytics: ${completed ? 'planting_task_completed' : 'planting_task_uncompleted'}',
      );
    }
  }

  void _shareCalendar(PlantingCalendar calendar) {
    final taskLines = calendar.tasks
        .map(
          (t) =>
              '• ${t.title} — ${DateFormat('MMM d').format(t.dueDate)}'
              '${t.completed ? ' ✓' : ''}',
        )
        .join('\n');
    Share.share(
      '🌱 ${calendar.cropName} Planting Calendar\n'
      'Season: ${calendar.season}\n'
      'Start: ${DateFormat('MMM d, yyyy').format(calendar.startDate)}\n\n'
      '$taskLines\n\n'
      'Powered by QYENOS',
      subject: '${calendar.cropName} Planting Calendar',
    );
    if (kDebugMode) {
      debugPrint('📊 Analytics: calendar_shared_simple');
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncCalendars =
        ref.watch(activeCalendarsProvider(widget.farmId));

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Planting Calendar',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: Color(0xFF1A1A2E),
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _viewMode == _CalendarViewMode.timeline
                  ? Icons.calendar_month_rounded
                  : Icons.format_list_bulleted_rounded,
              color: QyColors.primary900,
            ),
            tooltip: 'Toggle view',
            onPressed: _toggleView,
          ),
          asyncCalendars.whenOrNull(
            data: (calendars) => calendars.isNotEmpty
                ? IconButton(
                    icon: const Icon(
                      Icons.share_rounded,
                      color: Color(0xFF6B7280),
                    ),
                    tooltip: 'Share calendar',
                    onPressed: () => _shareCalendar(
                      calendars[_selectedCalendarIndex],
                    ),
                  )
                : null,
          ) ??
              const SizedBox.shrink(),
        ],
      ),
      body: asyncCalendars.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 40),
              const SizedBox(height: 12),
              Text('Could not load calendars: $err'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () =>
                    ref.invalidate(activeCalendarsProvider(widget.farmId)),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (calendars) {
          if (calendars.isEmpty) {
            return _EmptyCalendarView(
              onStart: () =>
                  context.push('/farms/${widget.farmId}/calendar/new'),
            );
          }

          final safeIndex =
              _selectedCalendarIndex.clamp(0, calendars.length - 1);
          final current = calendars[safeIndex];

          return Column(
            children: [
              if (calendars.length > 1)
                CropFilterTabs(
                  calendars: calendars,
                  selectedIndex: safeIndex,
                  onTabSelected: (i) {
                    setState(() => _selectedCalendarIndex = i);
                    if (kDebugMode) {
                      debugPrint(
                        '📊 Analytics: multi_crop_calendar_filter_used',
                      );
                    }
                  },
                ),
              Expanded(
                child: _viewMode == _CalendarViewMode.timeline
                    ? TimelineView(
                        tasks: current.tasks,
                        onTaskTap: (task) => context.push(
                          '/farms/${widget.farmId}/calendar'
                          '/${current.calendarId}/task/${task.taskId}',
                          extra: current,
                        ),
                        onTaskToggle: (task, done) =>
                            _handleTaskToggle(current, task, done),
                      )
                    : CalendarGridView(
                        tasks: current.tasks,
                        onTaskTap: (task) => context.push(
                          '/farms/${widget.farmId}/calendar'
                          '/${current.calendarId}/task/${task.taskId}',
                          extra: current,
                        ),
                        onTaskToggle: (task, done) =>
                            _handleTaskToggle(current, task, done),
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: QyColors.primary900,
        onPressed: () =>
            context.push('/farms/${widget.farmId}/calendar/new'),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'New Calendar',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

// ── Empty State ─────────────────────────────────────────────────

class _EmptyCalendarView extends StatelessWidget {
  const _EmptyCalendarView({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: QyColors.primary900.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.calendar_today_rounded,
                size: 40,
                color: QyColors.primary900,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'No Planting Calendar Yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A2E),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Create a personalized task schedule for any crop — '
              'we\'ll tell you exactly what to do and when.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF6B7280),
                height: 1.6,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: QyColors.primary900,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.add, color: Colors.white),
                label: const Text(
                  'Start a planting calendar',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                onPressed: onStart,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
