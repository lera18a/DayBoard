import 'package:day_board/core/domain/date_only.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DateOnly validation', () {
    test('accepts a leap day in a leap year', () {
      expect(DateOnly(2000, 2, 29).iso, '2000-02-29');
      expect(DateOnly(2024, 2, 29).iso, '2024-02-29');
    });

    test('rejects 29 February in a non-leap year', () {
      expect(() => DateOnly(1900, 2, 29), throwsArgumentError);
      expect(() => DateOnly(2026, 2, 29), throwsArgumentError);
    });

    test('rejects impossible months and days', () {
      expect(() => DateOnly(2026, 13, 1), throwsArgumentError);
      expect(() => DateOnly(2026, 0, 1), throwsArgumentError);
      expect(() => DateOnly(2026, 4, 31), throwsArgumentError);
      expect(() => DateOnly(2026, 1, 0), throwsArgumentError);
    });

    test('parses only YYYY-MM-DD', () {
      expect(DateOnly.parse('2026-12-11').iso, '2026-12-11');
      expect(() => DateOnly.parse('2026-2-3'), throwsFormatException);
      expect(() => DateOnly.parse('11.12.2026'), throwsFormatException);
      expect(() => DateOnly.parse('2026-02-30'), throwsArgumentError);
    });
  });

  group('DateOnly arithmetic', () {
    test('adds days across a month boundary', () {
      expect(DateOnly(2026, 1, 31).addDays(1).iso, '2026-02-01');
      expect(DateOnly(2026, 12, 31).addDays(1).iso, '2027-01-01');
    });

    test('adds days across a leap day', () {
      expect(DateOnly(2024, 2, 28).addDays(1).iso, '2024-02-29');
      expect(DateOnly(2024, 2, 29).addDays(1).iso, '2024-03-01');
    });

    test('subtracts days across a month boundary', () {
      expect(DateOnly(2026, 3, 1).addDays(-1).iso, '2026-02-28');
    });

    test('reports month bounds', () {
      final date = DateOnly(2026, 2, 14);

      expect(date.monthStart.iso, '2026-02-01');
      expect(date.monthEnd.iso, '2026-02-28');
      expect(DateOnly.daysInMonth(2024, 2), 29);
      expect(DateOnly.daysInMonth(2026, 12), 31);
    });
  });

  group('DateOnly comparison', () {
    test('compares by calendar value', () {
      expect(DateOnly(2026, 1, 1).isBefore(DateOnly(2026, 1, 2)), isTrue);
      expect(DateOnly(2026, 2, 1).isAfter(DateOnly(2026, 1, 31)), isTrue);
      expect(
        DateOnly(2026, 5, 5).compareTo(DateOnly(2026, 5, 5)),
        0,
      );
    });

    test('implements value equality and hashCode', () {
      final first = DateOnly(2026, 12, 11);
      final second = DateOnly(2026, 12, 11);
      final third = DateOnly(2026, 12, 12);

      expect(first, second);
      expect(first.hashCode, second.hashCode);
      expect(first, isNot(third));
    });

    test('converts from and to DateTime locally', () {
      final date = DateOnly.fromDateTime(DateTime(2026, 12, 11, 23, 59));
      final dateTime = date.toDateTime();

      expect(date.iso, '2026-12-11');
      expect(dateTime.year, 2026);
      expect(dateTime.month, 12);
      expect(dateTime.day, 11);
      expect(dateTime.hour, 0);
    });

    test('exposes the weekday', () {
      expect(DateOnly(2026, 12, 11).weekday, DateTime.friday);
    });
  });
}
