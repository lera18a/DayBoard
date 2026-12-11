import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/features/habits/domain/habit.dart';
import 'package:fpdart/fpdart.dart';

abstract interface class HabitRepository {
  Future<Either<AppFailure, List<Habit>>> readAll();

  Future<Either<AppFailure, Unit>> saveAll(List<Habit> habits);
}
