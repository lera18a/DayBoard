import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/features/profile/domain/profile_validation.dart';
import 'package:day_board/features/profile/domain/zodiac_sign.dart';
import 'package:day_board/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

export 'package:day_board/core/ui/format/interest_l10n.dart'
    show InterestL10n;

extension ZodiacSignL10n on ZodiacSign {
  String label(AppLocalizations l10n) {
    return switch (this) {
      ZodiacSign.aries => l10n.zodiacAries,
      ZodiacSign.taurus => l10n.zodiacTaurus,
      ZodiacSign.gemini => l10n.zodiacGemini,
      ZodiacSign.cancer => l10n.zodiacCancer,
      ZodiacSign.leo => l10n.zodiacLeo,
      ZodiacSign.virgo => l10n.zodiacVirgo,
      ZodiacSign.libra => l10n.zodiacLibra,
      ZodiacSign.scorpio => l10n.zodiacScorpio,
      ZodiacSign.sagittarius => l10n.zodiacSagittarius,
      ZodiacSign.capricorn => l10n.zodiacCapricorn,
      ZodiacSign.aquarius => l10n.zodiacAquarius,
      ZodiacSign.pisces => l10n.zodiacPisces,
    };
  }
}

extension BirthDateValidationErrorL10n on BirthDateValidationError {
  String message(AppLocalizations l10n) {
    return switch (this) {
      BirthDateValidationError.required => l10n.profileBirthDateRequired,
      BirthDateValidationError.future => l10n.profileBirthDateFuture,
      BirthDateValidationError.tooOld => l10n.profileBirthDateTooOld,
    };
  }
}

extension NameValidationErrorL10n on NameValidationError {
  String message(AppLocalizations l10n) {
    return switch (this) {
      NameValidationError.tooLong => l10n.profileNameTooLong,
    };
  }
}

extension DateOnlyProfileFormat on DateOnly {
  String formatLong(Locale locale) {
    return DateFormat.yMMMMd(locale.toLanguageTag()).format(toDateTime());
  }
}
