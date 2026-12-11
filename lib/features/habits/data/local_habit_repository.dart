import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/storage/versioned_document.dart';
import 'package:day_board/features/habits/domain/habit.dart';
import 'package:day_board/features/habits/domain/habit_repository.dart';
import 'package:day_board/features/habits/domain/habit_validation.dart';
import 'package:fpdart/fpdart.dart';

final class LocalHabitRepository implements HabitRepository {
  const LocalHabitRepository(this._documents);

  static const String _documentKey = 'habits';

  final VersionedDocumentStore _documents;

  @override
  Future<Either<AppFailure, List<Habit>>> readAll() async {
    try {
      final document = await _documents.read(_documentKey);
      final rawHabits = document?['habits'];
      if (rawHabits is! List) {
        return const Right<AppFailure, List<Habit>>(<Habit>[]);
      }

      final habits = <Habit>[];
      for (final rawHabit in rawHabits) {
        if (rawHabit is! Map) {
          continue;
        }
        try {
          final habit = Habit.fromJson(Map<String, dynamic>.from(rawHabit));
          if (validateHabitTitle(habit.title, habits) == null) {
            habits.add(habit);
          }
        } on FormatException {
          // Skip one malformed habit instead of losing the whole list.
        } on ArgumentError {
          // Skip a habit with an invalid stored date.
        }
      }
      return Right<AppFailure, List<Habit>>(habits);
    } on Object catch (error, stackTrace) {
      return Left<AppFailure, List<Habit>>(
        StorageFailure(cause: error, stackTrace: stackTrace),
      );
    }
  }

  @override
  Future<Either<AppFailure, Unit>> saveAll(List<Habit> habits) async {
    try {
      await _documents.write(_documentKey, <String, dynamic>{
        'habits': habits.map((habit) => habit.toJson()).toList(),
      });
      return const Right<AppFailure, Unit>(unit);
    } on Object catch (error, stackTrace) {
      return Left<AppFailure, Unit>(
        StorageFailure(cause: error, stackTrace: stackTrace),
      );
    }
  }
}
