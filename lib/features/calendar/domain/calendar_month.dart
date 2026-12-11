import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/features/calendar/domain/calendar_event.dart';
import 'package:flutter/foundation.dart';

/// A month in the local calendar, independent of any time zone.
@immutable
final class CalendarMonth implements Comparable<CalendarMonth> {
  factory CalendarMonth(int year, int month) {
    if (month < 1 || month > 12) {
      throw ArgumentError.value(month, 'month', 'Must be between 1 and 12');
    }
    return CalendarMonth._(year, month);
  }

  const CalendarMonth._(this.year, this.month);

  factory CalendarMonth.fromDate(DateOnly date) {
    return CalendarMonth(date.year, date.month);
  }

  final int year;
  final int month;

  DateOnly get firstDay => DateOnly(year, month, 1);

  int get daysInMonth => DateOnly.daysInMonth(year, month);

  CalendarMonth addMonths(int delta) {
    final shifted = DateTime(year, month + delta, 1);
    return CalendarMonth(shifted.year, shifted.month);
  }

  bool contains(DateOnly date) => date.year == year && date.month == month;

  /// Six Monday-first weeks covering this month.
  List<DateOnly> get gridDays {
    final first = firstDay;
    final offset = first.weekday - DateTime.monday;
    final gridStart = first.addDays(-offset);
    return List<DateOnly>.generate(42, (index) => gridStart.addDays(index));
  }

  @override
  int compareTo(CalendarMonth other) {
    if (year != other.year) {
      return year.compareTo(other.year);
    }
    return month.compareTo(other.month);
  }

  @override
  bool operator ==(Object other) {
    return other is CalendarMonth &&
        other.year == year &&
        other.month == month;
  }

  @override
  int get hashCode => Object.hash(year, month);

  @override
  String toString() => '$year-$month';
}

List<CalendarEvent> eventsForMonth(
  Iterable<CalendarEvent> events,
  CalendarMonth month,
) {
  return events.where((event) => month.contains(event.date)).toList();
}

List<CalendarEvent> eventsForDate(
  Iterable<CalendarEvent> events,
  DateOnly date,
) {
  final result = events.where((event) => event.date == date).toList();
  sortCalendarEvents(result);
  return result;
}

/// All-day events first, then by start time, then by title and id.
void sortCalendarEvents(List<CalendarEvent> events) {
  events.sort((first, second) {
    if (first.isAllDay != second.isAllDay) {
      return first.isAllDay ? -1 : 1;
    }
    final firstStart = first.startMinutes ?? -1;
    final secondStart = second.startMinutes ?? -1;
    if (firstStart != secondStart) {
      return firstStart.compareTo(secondStart);
    }
    final byTitle = first.title.toLowerCase().compareTo(
      second.title.toLowerCase(),
    );
    if (byTitle != 0) {
      return byTitle;
    }
    return first.id.compareTo(second.id);
  });
}
