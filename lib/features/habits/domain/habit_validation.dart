import 'package:day_board/features/habits/domain/habit.dart';

const int maxHabitTitleLength = 60;

enum HabitValidationError { required, tooLong, duplicate }

HabitValidationError? validateHabitTitle(
  String title,
  Iterable<Habit> habits, {
  String? ignoreId,
}) {
  final trimmed = title.trim();
  if (trimmed.isEmpty) {
    return HabitValidationError.required;
  }
  if (trimmed.length > maxHabitTitleLength) {
    return HabitValidationError.tooLong;
  }

  final normalized = trimmed.toLowerCase();
  for (final habit in habits) {
    if (habit.id == ignoreId) {
      continue;
    }
    if (habit.title.trim().toLowerCase() == normalized) {
      return HabitValidationError.duplicate;
    }
  }
  return null;
}
