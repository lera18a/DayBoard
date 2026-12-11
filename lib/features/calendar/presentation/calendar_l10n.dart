import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/ui/theme/app_colors.dart';
import 'package:day_board/features/calendar/domain/calendar_event.dart';
import 'package:day_board/features/calendar/domain/calendar_event_validation.dart';
import 'package:day_board/features/calendar/domain/calendar_month.dart';
import 'package:day_board/features/calendar/domain/event_color.dart';
import 'package:day_board/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

extension EventColorL10n on EventColor {
  String label(AppLocalizations l10n) {
    return switch (this) {
      EventColor.purple => l10n.eventColorPurple,
      EventColor.pink => l10n.eventColorPink,
      EventColor.blue => l10n.eventColorBlue,
      EventColor.green => l10n.eventColorGreen,
      EventColor.orange => l10n.eventColorOrange,
    };
  }

  Color get color {
    return switch (this) {
      EventColor.purple => AppColors.primary,
      EventColor.pink => const Color(0xFFD9689A),
      EventColor.blue => const Color(0xFF3F5BD9),
      EventColor.green => AppColors.success,
      EventColor.orange => const Color(0xFFD97706),
    };
  }
}

extension EventValidationErrorL10n on EventValidationError {
  String message(AppLocalizations l10n) {
    return switch (this) {
      EventValidationError.titleRequired => l10n.calendarEventTitleRequired,
      EventValidationError.titleTooLong => l10n.calendarEventTitleTooLong,
      EventValidationError.descriptionTooLong =>
        l10n.calendarDescriptionTooLong,
      EventValidationError.endWithoutStart => l10n.calendarEndWithoutStart,
      EventValidationError.endNotAfterStart => l10n.calendarEndBeforeStart,
      EventValidationError.timeOutOfRange => l10n.calendarEndBeforeStart,
    };
  }
}

String formatMonthTitle(CalendarMonth month, Locale locale) {
  final raw = DateFormat.yMMMM(locale.toLanguageTag()).format(
    DateTime(month.year, month.month),
  );
  final withoutSuffix = raw.replaceFirst(RegExp(r'\s*г\.$'), '');
  return _capitalize(withoutSuffix);
}

String formatDayHeading(DateOnly date, Locale locale) {
  final raw = DateFormat.yMMMMEEEEd(locale.toLanguageTag()).format(
    date.toDateTime(),
  );
  return _capitalize(_withoutRuYearSuffix(raw));
}

String formatDateLong(DateOnly date, Locale locale) {
  final raw = DateFormat.yMMMMd(locale.toLanguageTag()).format(
    date.toDateTime(),
  );
  return _capitalize(_withoutRuYearSuffix(raw));
}

List<String> weekdayLabels(Locale locale) {
  final formatter = DateFormat.E(locale.toLanguageTag());
  final monday = DateTime(2024, 1, 1);
  return List<String>.generate(
    7,
    (index) => _capitalize(formatter.format(monday.add(Duration(days: index)))),
  );
}

String formatMinutes(int minutes, BuildContext context) {
  final localizations = MaterialLocalizations.of(context);
  return localizations.formatTimeOfDay(
    TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
}

String formatEventTime(
  CalendarEvent event,
  BuildContext context,
  AppLocalizations l10n,
) {
  final start = event.startMinutes;
  if (start == null) {
    return l10n.calendarAllDay;
  }
  final startLabel = formatMinutes(start, context);
  final end = event.endMinutes;
  if (end == null) {
    return startLabel;
  }
  return '$startLabel – ${formatMinutes(end, context)}';
}

String _capitalize(String value) {
  if (value.isEmpty) {
    return value;
  }
  return value[0].toUpperCase() + value.substring(1);
}

String _withoutRuYearSuffix(String value) {
  return value.replaceFirst(RegExp(r'\s*г\.$'), '');
}
