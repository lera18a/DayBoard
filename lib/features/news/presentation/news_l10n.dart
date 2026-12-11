import 'package:day_board/core/ui/format/interest_l10n.dart';
import 'package:day_board/features/news/domain/news_ranking.dart';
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

String newsReasonLabel(
  NewsReason reason,
  AppLocalizations l10n,
  Locale locale,
  DateTime now,
  DateTime publishedAt,
) {
  return switch (reason.type) {
    NewsReasonType.interest => l10n.newsReasonInterest(
      reason.interest?.label(l10n) ?? '',
    ),
    NewsReasonType.likedCategory => l10n.newsReasonLikedCategory(
      reason.count ?? 0,
      reason.interest?.label(l10n) ?? '',
    ),
    NewsReasonType.dislikedCategory => l10n.newsReasonDislikedCategory(
      reason.count ?? 0,
      reason.interest?.label(l10n) ?? '',
    ),
    NewsReasonType.markedLike => l10n.newsReasonMarkedLike,
    NewsReasonType.markedDislike => l10n.newsReasonMarkedDislike,
    NewsReasonType.fresh => l10n.newsReasonFresh,
    NewsReasonType.published => l10n.newsReasonPublished(
      formatRelativeTime(publishedAt, now, l10n, locale),
    ),
  };
}
