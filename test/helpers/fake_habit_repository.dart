import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/features/habits/domain/habit.dart';
import 'package:day_board/features/habits/domain/habit_repository.dart';
import 'package:fpdart/fpdart.dart';

final class FakeHabitRepository implements HabitRepository {
  FakeHabitRepository({List<Habit>? habits})
    : habits = List<Habit>.of(habits ?? const <Habit>[]);

  List<Habit> habits;
  AppFailure? readFailure;
  AppFailure? saveFailure;
  int readCalls = 0;
  int saveCalls = 0;

  @override
  Future<Either<AppFailure, List<Habit>>> readAll() async {
    readCalls += 1;
    final failure = readFailure;
    if (failure != null) {
      return Left<AppFailure, List<Habit>>(failure);
    }
    return Right<AppFailure, List<Habit>>(
      List<Habit>.unmodifiable(habits),
    );
  }

  @override
  Future<Either<AppFailure, Unit>> saveAll(List<Habit> habits) async {
    saveCalls += 1;
    final failure = saveFailure;
    if (failure != null) {
      return Left<AppFailure, Unit>(failure);
    }
    this.habits = List<Habit>.of(habits);
    return const Right<AppFailure, Unit>(unit);
  }
}
