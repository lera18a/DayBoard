import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/features/calendar/domain/calendar_event.dart';
import 'package:day_board/features/calendar/domain/calendar_event_validation.dart';
import 'package:day_board/features/calendar/domain/calendar_month.dart';
import 'package:day_board/features/calendar/domain/event_color.dart';
import 'package:flutter_test/flutter_test.dart';

CalendarEventDraft draft({
  String title = 'Встреча',
  DateOnly? date,
  EventColor color = EventColor.purple,
  String description = '',
  int? startMinutes = 600,
  int? endMinutes = 660,
}) {
  return CalendarEventDraft(
    title: title,
    date: date ?? DateOnly(2026, 12, 5),
    color: color,
    description: description,
    startMinutes: startMinutes,
    endMinutes: endMinutes,
  );
}

void main() {
  group('Event validation', () {
    test('accepts all-day, start-only and full time events', () {
      expect(
        validateCalendarEvent(draft(startMinutes: null, endMinutes: null)),
        isEmpty,
      );
      expect(validateCalendarEvent(draft(endMinutes: null)), isEmpty);
      expect(validateCalendarEvent(draft()), isEmpty);
    });

    test('requires a non-empty title', () {
      expect(
        validateCalendarEvent(draft(title: '   ')),
        contains(EventValidationError.titleRequired),
      );
    });

    test('limits title and description length', () {
      expect(
        validateCalendarEvent(draft(title: 'a' * 121)),
        contains(EventValidationError.titleTooLong),
      );
      expect(
        validateCalendarEvent(draft(description: 'a' * 501)),
        contains(EventValidationError.descriptionTooLong),
      );
    });

    test('rejects an end without a start', () {
      expect(
        validateCalendarEvent(draft(startMinutes: null, endMinutes: 660)),
        contains(EventValidationError.endWithoutStart),
      );
    });

    test('rejects an end that is not later than the start', () {
      expect(
        validateCalendarEvent(draft(startMinutes: 600, endMinutes: 600)),
        contains(EventValidationError.endNotAfterStart),
      );
      expect(
        validateCalendarEvent(draft(startMinutes: 600, endMinutes: 500)),
        contains(EventValidationError.endNotAfterStart),
      );
    });

    test('rejects out-of-range minutes', () {
      expect(
        validateCalendarEvent(draft(startMinutes: -1, endMinutes: 10)),
        contains(EventValidationError.timeOutOfRange),
      );
      expect(
        validateCalendarEvent(draft(startMinutes: 600, endMinutes: 1440)),
        contains(EventValidationError.timeOutOfRange),
      );
    });
  });

  group('CalendarMonth', () {
    test('builds a Monday-first six-week grid', () {
      final month = CalendarMonth(2026, 12);
      final days = month.gridDays;

      expect(days, hasLength(42));
      expect(days.first, DateOnly(2026, 11, 30));
      expect(days.first.weekday, DateTime.monday);
      expect(days[1], DateOnly(2026, 12, 1));
      expect(days.last, DateOnly(2027, 1, 10));
    });

    test('moves across year boundaries', () {
      expect(CalendarMonth(2026, 12).addMonths(1), CalendarMonth(2027, 1));
      expect(CalendarMonth(2026, 1).addMonths(-1), CalendarMonth(2025, 12));
    });

    test('reports month membership and bounds', () {
      final month = CalendarMonth(2026, 2);

      expect(month.firstDay, DateOnly(2026, 2, 1));
      expect(month.daysInMonth, 28);
      expect(month.contains(DateOnly(2026, 2, 28)), isTrue);
      expect(month.contains(DateOnly(2026, 3, 1)), isFalse);
      expect(CalendarMonth(2024, 2).daysInMonth, 29);
    });
  });

  group('Event queries and ordering', () {
    final allDay = CalendarEvent(
      id: 'all-day',
      title: 'День рождения',
      date: DateOnly(2026, 12, 5),
      color: EventColor.pink,
    );
    final morning = CalendarEvent(
      id: 'morning',
      title: 'Встреча',
      date: DateOnly(2026, 12, 5),
      color: EventColor.purple,
      startMinutes: 540,
    );
    final afternoon = CalendarEvent(
      id: 'afternoon',
      title: 'Созвон',
      date: DateOnly(2026, 12, 5),
      color: EventColor.blue,
      startMinutes: 900,
    );
    final otherDay = CalendarEvent(
      id: 'other-day',
      title: 'Завтра',
      date: DateOnly(2026, 12, 6),
      color: EventColor.green,
      startMinutes: 600,
    );

    test('filters by month and date', () {
      final monthEvents = eventsForMonth(
        <CalendarEvent>[allDay, morning, otherDay],
        CalendarMonth(2026, 12),
      );
      expect(monthEvents, hasLength(3));

      final dayEvents = eventsForDate(
        <CalendarEvent>[afternoon, allDay, morning, otherDay],
        DateOnly(2026, 12, 5),
      );
      expect(
        dayEvents.map((event) => event.id),
        <String>['all-day', 'morning', 'afternoon'],
      );
    });

    test('sorts all-day first, then by start and title', () {
      final first = CalendarEvent(
        id: 'a',
        title: 'A',
        date: DateOnly(2026, 12, 5),
        color: EventColor.purple,
        startMinutes: 540,
      );
      final second = CalendarEvent(
        id: 'b',
        title: 'B',
        date: DateOnly(2026, 12, 5),
        color: EventColor.purple,
        startMinutes: 540,
      );
      final list = <CalendarEvent>[second, afternoon, first, allDay];

      sortCalendarEvents(list);

      expect(
        list.map((event) => event.id),
        <String>['all-day', 'a', 'b', 'afternoon'],
      );
    });
  });

  group('Event JSON', () {
    test('round-trips a timed event', () {
      final event = CalendarEvent(
        id: 'id',
        title: 'Встреча',
        date: DateOnly(2026, 12, 5),
        color: EventColor.orange,
        description: 'Детали',
        startMinutes: 600,
        endMinutes: 660,
      );

      expect(CalendarEvent.fromJson(event.toJson()), event);
    });

    test('round-trips an all-day event', () {
      final event = CalendarEvent(
        id: 'id',
        title: 'Отпуск',
        date: DateOnly(2026, 12, 5),
        color: EventColor.green,
      );

      expect(CalendarEvent.fromJson(event.toJson()), event);
    });

    test('rejects malformed documents and unknown colours', () {
      expect(
        () => CalendarEvent.fromJson(<String, dynamic>{
          'id': 'id',
          'title': 'x',
          'date': 'not-a-date',
          'color': 'purple',
          'description': '',
          'startMinutes': null,
          'endMinutes': null,
        }),
        throwsFormatException,
      );
      expect(
        () => CalendarEvent.fromJson(<String, dynamic>{
          'id': 'id',
          'title': 'x',
          'date': '2026-12-05',
          'color': 'unknown',
          'description': '',
          'startMinutes': null,
          'endMinutes': null,
        }),
        throwsFormatException,
      );
    });

    test('clears times when converting to all-day', () {
      final event = CalendarEvent(
        id: 'id',
        title: 'Встреча',
        date: DateOnly(2026, 12, 5),
        color: EventColor.purple,
        startMinutes: 600,
        endMinutes: 660,
      );

      final allDay = event.copyWith(clearTimes: true);

      expect(allDay.isAllDay, isTrue);
      expect(allDay.endMinutes, isNull);
    });
  });
}
