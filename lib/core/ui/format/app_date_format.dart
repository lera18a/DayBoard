import 'package:day_board/core/domain/date_only.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

String formatDayHeading(DateOnly date, Locale locale) {
  final raw = DateFormat.yMMMMEEEEd(locale.toLanguageTag()).format(
    date.toDateTime(),
  );
  return capitalize(withoutRuYearSuffix(raw));
}

String formatDateLong(DateOnly date, Locale locale) {
  final raw = DateFormat.yMMMMd(locale.toLanguageTag()).format(
    date.toDateTime(),
  );
  return capitalize(withoutRuYearSuffix(raw));
}

List<String> weekdayLabels(Locale locale) {
  final formatter = DateFormat.E(locale.toLanguageTag());
  final monday = DateTime(2024, 1, 1);
  return List<String>.generate(
    7,
    (index) => capitalize(formatter.format(monday.add(Duration(days: index)))),
  );
}

String formatMinutes(int minutes, BuildContext context) {
  final localizations = MaterialLocalizations.of(context);
  return localizations.formatTimeOfDay(
    TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
}

String capitalize(String value) {
  if (value.isEmpty) {
    return value;
  }
  return value[0].toUpperCase() + value.substring(1);
}

String withoutRuYearSuffix(String value) {
  return value.replaceFirst(RegExp(r'\s*г\.$'), '');
}
