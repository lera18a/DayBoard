import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/features/habits/domain/habit.dart';
import 'package:day_board/features/habits/domain/habit_validation.dart';
import 'package:flutter_test/flutter_test.dart';

Habit habit({
  String id = 'habit-1',
  String title = 'Читать',
  DateOnly? createdAt,
  Set<DateOnly> completions = const <DateOnly>{},
}) {
  return Habit(
    id: id,
    title: title,
    createdAt: createdAt ?? DateOnly(2026, 12, 1),
    completions: completions,
  );
}

void main() {
  group('Habit validation', () {
    final existing = <Habit>[habit(title: 'Читать')];

    test('requires a non-empty trimmed name', () {
      expect(
        validateHabitTitle('   ', existing),
        HabitValidationError.required,
      );
      expect(validateHabitTitle('  Читать  ', const <Habit>[]), isNull);
    });

    test('limits the name to 60 characters', () {
      expect(validateHabitTitle('a' * 60, existing), isNull);
      expect(
        validateHabitTitle('a' * 61, existing),
        HabitValidationError.tooLong,
      );
    });

    test('rejects duplicates ignoring case and spaces', () {
      expect(
        validateHabitTitle(' читать ', existing),
        HabitValidationError.duplicate,
      );
    });

    test('ignores the edited habit itself', () {
      expect(
        validateHabitTitle('Читать', existing, ignoreId: 'habit-1'),
        isNull,
      );
    });
  });

  group('Habit toggles', () {
    test('adds and removes a completion for the selected date', () {
      final date = DateOnly(2026, 12, 5);
      final completed = habit().toggle(date);

      expect(completed.isCompleted(date), isTrue);
      expect(completed.completions, hasLength(1));

      final uncompleted = completed.toggle(date);
      expect(uncompleted.isCompleted(date), isFalse);
      expect(uncompleted.completions, isEmpty);
    });

    test('keeps the original habit immutable', () {
      final original = habit();
      original.toggle(DateOnly(2026, 12, 5));

      expect(original.completions, isEmpty);
    });

    test('allows dates before creation', () {
      final early = habit(createdAt: DateOnly(2026, 12, 10))
          .toggle(DateOnly(2026, 12, 3));

      expect(early.isCompleted(DateOnly(2026, 12, 3)), isTrue);
    });
  });

  group('Habit streak', () {
    test('returns 0 without completions', () {
      expect(habit().streakOn(DateOnly(2026, 12, 5)), 0);
    });

    test('counts consecutive days ending at the latest completion', () {
      final value = habit(
        completions: <DateOnly>{
          DateOnly(2026, 12, 3),
          DateOnly(2026, 12, 4),
          DateOnly(2026, 12, 5),
        },
      );

      expect(value.streakOn(DateOnly(2026, 12, 5)), 3);
      expect(value.streakOn(DateOnly(2026, 12, 6)), 3);
      expect(value.streakOn(DateOnly(2026, 12, 4)), 2);
    });

    test('stops at a missed day', () {
      final value = habit(
        completions: <DateOnly>{
          DateOnly(2026, 12, 3),
          DateOnly(2026, 12, 5),
        },
      );

      expect(value.streakOn(DateOnly(2026, 12, 5)), 1);
    });

    test('ignores completions after the selected date', () {
      final value = habit(
        completions: <DateOnly>{
          DateOnly(2026, 12, 3),
          DateOnly(2026, 12, 7),
        },
      );

      expect(value.streakOn(DateOnly(2026, 12, 5)), 1);
      expect(value.streakOn(DateOnly(2026, 12, 2)), 0);
    });
  });

  group('Habit history', () {
    test('returns 30 ordered days ending on the selected date', () {
      final selected = DateOnly(2026, 12, 5);
      final history = habit().historyEndingOn(selected);

      expect(history, hasLength(30));
      expect(history.first.date, DateOnly(2026, 11, 6));
      expect(history.last.date, selected);
    });

    test('marks completions before creation', () {
      final selected = DateOnly(2026, 12, 5);
      final early = DateOnly(2026, 12, 3);
      final history = habit(
        createdAt: DateOnly(2026, 12, 4),
        completions: <DateOnly>{early},
      ).historyEndingOn(selected);

      final entry = history.firstWhere((item) => item.date == early);
      expect(entry.completed, isTrue);
    });

    test('returns no entries for a non-positive range', () {
      expect(habit().historyEndingOn(DateOnly(2026, 12, 5), days: 0), isEmpty);
    });
  });

  group('Habit JSON', () {
    test('round-trips with sorted completions', () {
      final value = habit(
        completions: <DateOnly>{
          DateOnly(2026, 12, 5),
          DateOnly(2026, 12, 3),
        },
      );

      final json = value.toJson();
      expect(
        json['completions'],
        <String>['2026-12-03', '2026-12-05'],
      );
      expect(Habit.fromJson(json), value);
    });

    test('rejects malformed habit documents', () {
      expect(
        () => Habit.fromJson(<String, dynamic>{'id': 'id'}),
        throwsFormatException,
      );
      expect(
        () => Habit.fromJson(<String, dynamic>{
          'id': 'id',
          'title': 'x',
          'createdAt': 'not-a-date',
          'completions': <String>[],
        }),
        throwsFormatException,
      );
    });

    test('keeps completions immutable', () {
      expect(
        () => habit().completions.add(DateOnly(2026, 12, 5)),
        throwsUnsupportedError,
      );
    });
  });
}
