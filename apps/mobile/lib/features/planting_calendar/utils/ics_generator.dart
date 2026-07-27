// QYENOS — ICS Calendar Export Utility
// Loop 188: Client-side .ics file generation from a PlantingCalendar.
// One-way snapshot export — changes in Qyenos do NOT sync back to device calendar.

import 'package:qyenos/features/planting_calendar/domain/entities/planting_calendar.dart';

/// Generates a valid VCALENDAR .ics string from a [PlantingCalendar].
/// Each task becomes a VEVENT with DTSTART and DTEND on the same day.
String generateIcs(PlantingCalendar calendar) {
  final sb = StringBuffer();

  // VCALENDAR header
  sb.writeln('BEGIN:VCALENDAR');
  sb.writeln('VERSION:2.0');
  sb.writeln('PRODID:-//QYENOS//Planting Calendar//EN');
  sb.writeln('CALSCALE:GREGORIAN');
  sb.writeln('METHOD:PUBLISH');
  sb.writeln('X-WR-CALNAME:${calendar.cropName} – ${calendar.season}');
  sb.writeln('X-WR-TIMEZONE:Africa/Lagos');

  for (final task in calendar.tasks) {
    final dtStart = _formatIcsDate(task.dueDate);
    // Events are all-day: DTEND is the next day
    final dtEnd = _formatIcsDate(task.dueDate.add(const Duration(days: 1)));
    final uid =
        '${task.taskId}-${task.dueDate.millisecondsSinceEpoch}@qyenos.app';
    final now = _formatIcsDateTime(DateTime.now());

    sb.writeln('BEGIN:VEVENT');
    sb.writeln('UID:$uid');
    sb.writeln('DTSTAMP:$now');
    sb.writeln('DTSTART;VALUE=DATE:$dtStart');
    sb.writeln('DTEND;VALUE=DATE:$dtEnd');
    sb.writeln('SUMMARY:${_escapeIcs(task.title)} [${calendar.cropName}]');
    sb.writeln(
      'DESCRIPTION:${_escapeIcs(task.description ?? 'Complete this farming task on schedule.')}',
    );
    sb.writeln('CATEGORIES:Farming,QYENOS');
    sb.writeln('STATUS:${task.completed ? 'COMPLETED' : 'CONFIRMED'}');
    sb.writeln('END:VEVENT');
  }

  sb.writeln('END:VCALENDAR');
  return sb.toString();
}

/// Format as YYYYMMDD (all-day event format).
String _formatIcsDate(DateTime dt) {
  return '${dt.year.toString().padLeft(4, '0')}'
      '${dt.month.toString().padLeft(2, '0')}'
      '${dt.day.toString().padLeft(2, '0')}';
}

/// Format as YYYYMMDDTHHmmssZ (UTC timestamp).
String _formatIcsDateTime(DateTime dt) {
  final utc = dt.toUtc();
  return '${_formatIcsDate(utc)}T'
      '${utc.hour.toString().padLeft(2, '0')}'
      '${utc.minute.toString().padLeft(2, '0')}'
      '${utc.second.toString().padLeft(2, '0')}Z';
}

/// Escape special ICS characters in text fields.
String _escapeIcs(String text) {
  return text
      .replaceAll(r'\', r'\\')
      .replaceAll(';', r'\;')
      .replaceAll(',', r'\,')
      .replaceAll('\n', r'\n');
}
