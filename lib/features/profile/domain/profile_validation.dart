import 'package:day_board/core/domain/date_only.dart';

enum BirthDateValidationError { required, future, tooOld }

enum NameValidationError { tooLong }

abstract final class ProfileValidation {
  static const int maxNameLength = 60;

  static final DateOnly minimumBirthDate = DateOnly(1900, 1, 1);

  static NameValidationError? validateName(String name) {
    return name.trim().length > maxNameLength
        ? NameValidationError.tooLong
        : null;
  }

  static BirthDateValidationError? validateBirthDate(
    DateOnly? birthDate,
    DateOnly today,
  ) {
    if (birthDate == null) {
      return BirthDateValidationError.required;
    }
    if (birthDate.isAfter(today)) {
      return BirthDateValidationError.future;
    }
    if (birthDate.isBefore(minimumBirthDate)) {
      return BirthDateValidationError.tooOld;
    }
    return null;
  }
}
