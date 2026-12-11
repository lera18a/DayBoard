import 'package:day_board/features/habits/domain/habit_validation.dart';
import 'package:day_board/l10n/app_localizations.dart';

extension HabitValidationErrorL10n on HabitValidationError {
  String message(AppLocalizations l10n) {
    return switch (this) {
      HabitValidationError.required => l10n.habitsNameRequired,
      HabitValidationError.tooLong => l10n.habitsNameTooLong,
      HabitValidationError.duplicate => l10n.habitsDuplicate,
    };
  }
}
