import 'package:flutter/foundation.dart';

/// An immutable calendar date without a time or time zone.
///
/// Stored dates never pass through UTC, which keeps an event on the same day
/// regardless of the browser time zone.
@immutable
final class DateOnly implements Comparable<DateOnly> {
  const DateOnly._(this.year, this.month, this.day);

  factory DateOnly(int year, int month, int day) {
    if (year < 1 || year > 9999) {
      throw ArgumentError.value(year, 'year', 'Must be between 1 and 9999');
    }
    if (month < 1 || month > 12) {
      throw ArgumentError.value(month, 'month', 'Must be between 1 and 12');
    }
    final lastDay = _daysInMonth(year, month);
    if (day < 1 || day > lastDay) {
      throw ArgumentError.value(day, 'day', 'Must be between 1 and $lastDay');
    }
    return DateOnly._(year, month, day);
  }

  factory DateOnly.parse(String value) {
    final match = _isoPattern.firstMatch(value);
    if (match == null) {
      throw FormatException('Expected YYYY-MM-DD', value);
    }
    return DateOnly(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );
  }

  static DateOnly? tryParse(String value) {
    try {
      return DateOnly.parse(value);
    } on FormatException {
      return null;
    } on ArgumentError {
      return null;
    }
  }

  factory DateOnly.fromDateTime(DateTime date) {
    return DateOnly._(date.year, date.month, date.day);
  }

  static final RegExp _isoPattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  final int year;
  final int month;
  final int day;

  static DateOnly today(DateTime now) => DateOnly.fromDateTime(now);

  static int daysInMonth(int year, int month) {
    if (month < 1 || month > 12) {
      throw ArgumentError.value(month, 'month', 'Must be between 1 and 12');
    }
    return _daysInMonth(year, month);
  }

  static int _daysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  String get iso {
    final paddedMonth = month.toString().padLeft(2, '0');
    final paddedDay = day.toString().padLeft(2, '0');
    return '$year-$paddedMonth-$paddedDay';
  }

  /// Local midnight for this date.
  DateTime toDateTime() => DateTime(year, month, day);

  int get weekday => toDateTime().weekday;

  DateOnly get monthStart => DateOnly(year, month, 1);

  DateOnly get monthEnd => DateOnly(year, month, _daysInMonth(year, month));

  DateOnly addDays(int days) {
    if (days == 0) {
      return this;
    }
    final shifted = DateTime(year, month, day + days);
    return DateOnly.fromDateTime(shifted);
  }

  bool isBefore(DateOnly other) => compareTo(other) < 0;

  bool isAfter(DateOnly other) => compareTo(other) > 0;

  bool isSameDay(DateOnly other) => this == other;

  @override
  int compareTo(DateOnly other) {
    if (year != other.year) {
      return year.compareTo(other.year);
    }
    if (month != other.month) {
      return month.compareTo(other.month);
    }
    return day.compareTo(other.day);
  }

  @override
  bool operator ==(Object other) {
    return other is DateOnly &&
        other.year == year &&
        other.month == month &&
        other.day == day;
  }

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => iso;
}
