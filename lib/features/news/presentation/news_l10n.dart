import 'package:day_board/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

String formatRelativeTime(
  DateTime publishedAt,
  DateTime now,
  AppLocalizations l10n,
  Locale locale,
) {
  final difference = now.toUtc().difference(publishedAt.toUtc());
  if (difference.inSeconds < 60) {
    return l10n.timeJustNow;
  }
  if (difference.inMinutes < 60) {
    return l10n.timeMinutesAgo(difference.inMinutes);
  }
  if (difference.inHours < 24) {
    return l10n.timeHoursAgo(difference.inHours);
  }
  if (difference.inDays < 7) {
    return l10n.timeDaysAgo(difference.inDays);
  }
  return DateFormat.yMMMd(locale.toLanguageTag()).format(
    publishedAt.toLocal(),
  );
}

String formatAbsoluteTime(DateTime value, Locale locale) {
  return DateFormat.yMMMd(locale.toLanguageTag())
      .add_Hm()
      .format(value.toLocal());
}

String formatCacheTime(DateTime value, Locale locale) {
  return DateFormat.yMMMd(locale.toLanguageTag())
      .add_Hm()
      .format(value.toLocal());
}
