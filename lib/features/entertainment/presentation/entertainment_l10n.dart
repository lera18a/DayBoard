import 'package:day_board/core/domain/zodiac_sign.dart';
import 'package:day_board/features/entertainment/domain/affirmation.dart';
import 'package:day_board/features/entertainment/domain/tarot_card.dart';
import 'package:day_board/l10n/app_localizations.dart';

String tarotCardName(TarotCard card, AppLocalizations l10n) {
  if (card.arcana == TarotArcana.major) {
    return switch (card.majorIndex!) {
      0 => l10n.tarotMajor0Name,
      1 => l10n.tarotMajor1Name,
      2 => l10n.tarotMajor2Name,
      3 => l10n.tarotMajor3Name,
      4 => l10n.tarotMajor4Name,
      5 => l10n.tarotMajor5Name,
      6 => l10n.tarotMajor6Name,
      7 => l10n.tarotMajor7Name,
      8 => l10n.tarotMajor8Name,
      9 => l10n.tarotMajor9Name,
      10 => l10n.tarotMajor10Name,
      11 => l10n.tarotMajor11Name,
      12 => l10n.tarotMajor12Name,
      13 => l10n.tarotMajor13Name,
      14 => l10n.tarotMajor14Name,
      15 => l10n.tarotMajor15Name,
      16 => l10n.tarotMajor16Name,
      17 => l10n.tarotMajor17Name,
      18 => l10n.tarotMajor18Name,
      19 => l10n.tarotMajor19Name,
      20 => l10n.tarotMajor20Name,
      _ => l10n.tarotMajor21Name,
    };
  }
  return l10n.tarotMinorName(
    _rankName(card.rank!, l10n),
    _suitName(card.suit!, l10n),
  );
}

String tarotCardMeaning(TarotCard card, AppLocalizations l10n) {
  if (card.arcana == TarotArcana.major) {
    return switch (card.majorIndex!) {
      0 => l10n.tarotMajor0Meaning,
      1 => l10n.tarotMajor1Meaning,
      2 => l10n.tarotMajor2Meaning,
      3 => l10n.tarotMajor3Meaning,
      4 => l10n.tarotMajor4Meaning,
      5 => l10n.tarotMajor5Meaning,
      6 => l10n.tarotMajor6Meaning,
      7 => l10n.tarotMajor7Meaning,
      8 => l10n.tarotMajor8Meaning,
      9 => l10n.tarotMajor9Meaning,
      10 => l10n.tarotMajor10Meaning,
      11 => l10n.tarotMajor11Meaning,
      12 => l10n.tarotMajor12Meaning,
      13 => l10n.tarotMajor13Meaning,
      14 => l10n.tarotMajor14Meaning,
      15 => l10n.tarotMajor15Meaning,
      16 => l10n.tarotMajor16Meaning,
      17 => l10n.tarotMajor17Meaning,
      18 => l10n.tarotMajor18Meaning,
      19 => l10n.tarotMajor19Meaning,
      20 => l10n.tarotMajor20Meaning,
      _ => l10n.tarotMajor21Meaning,
    };
  }
  return l10n.tarotMinorMeaning(
    _rankMeaning(card.rank!, l10n),
    _suitTheme(card.suit!, l10n),
  );
}

List<String> affirmations(AppLocalizations l10n) {
  return <String>[
    l10n.affirmation0,
    l10n.affirmation1,
    l10n.affirmation2,
    l10n.affirmation3,
    l10n.affirmation4,
    l10n.affirmation5,
    l10n.affirmation6,
    l10n.affirmation7,
    l10n.affirmation8,
    l10n.affirmation9,
    l10n.affirmation10,
    l10n.affirmation11,
  ];
}

String affirmationFor(
  DateTime date,
  ZodiacSign sign,
  AppLocalizations l10n,
) {
  final list = affirmations(l10n);
  return list[affirmationIndex(date, sign.name, list.length)];
}

String _rankName(TarotRank rank, AppLocalizations l10n) {
  return switch (rank) {
    TarotRank.ace => l10n.tarotRankAceName,
    TarotRank.two => l10n.tarotRankTwoName,
    TarotRank.three => l10n.tarotRankThreeName,
    TarotRank.four => l10n.tarotRankFourName,
    TarotRank.five => l10n.tarotRankFiveName,
    TarotRank.six => l10n.tarotRankSixName,
    TarotRank.seven => l10n.tarotRankSevenName,
    TarotRank.eight => l10n.tarotRankEightName,
    TarotRank.nine => l10n.tarotRankNineName,
    TarotRank.ten => l10n.tarotRankTenName,
    TarotRank.page => l10n.tarotRankPageName,
    TarotRank.knight => l10n.tarotRankKnightName,
    TarotRank.queen => l10n.tarotRankQueenName,
    TarotRank.king => l10n.tarotRankKingName,
  };
}

String _rankMeaning(TarotRank rank, AppLocalizations l10n) {
  return switch (rank) {
    TarotRank.ace => l10n.tarotRankAceMeaning,
    TarotRank.two => l10n.tarotRankTwoMeaning,
    TarotRank.three => l10n.tarotRankThreeMeaning,
    TarotRank.four => l10n.tarotRankFourMeaning,
    TarotRank.five => l10n.tarotRankFiveMeaning,
    TarotRank.six => l10n.tarotRankSixMeaning,
    TarotRank.seven => l10n.tarotRankSevenMeaning,
    TarotRank.eight => l10n.tarotRankEightMeaning,
    TarotRank.nine => l10n.tarotRankNineMeaning,
    TarotRank.ten => l10n.tarotRankTenMeaning,
    TarotRank.page => l10n.tarotRankPageMeaning,
    TarotRank.knight => l10n.tarotRankKnightMeaning,
    TarotRank.queen => l10n.tarotRankQueenMeaning,
    TarotRank.king => l10n.tarotRankKingMeaning,
  };
}

String _suitName(TarotSuit suit, AppLocalizations l10n) {
  return switch (suit) {
    TarotSuit.wands => l10n.tarotSuitWandsName,
    TarotSuit.cups => l10n.tarotSuitCupsName,
    TarotSuit.swords => l10n.tarotSuitSwordsName,
    TarotSuit.pentacles => l10n.tarotSuitPentaclesName,
  };
}

String _suitTheme(TarotSuit suit, AppLocalizations l10n) {
  return switch (suit) {
    TarotSuit.wands => l10n.tarotSuitWandsTheme,
    TarotSuit.cups => l10n.tarotSuitCupsTheme,
    TarotSuit.swords => l10n.tarotSuitSwordsTheme,
    TarotSuit.pentacles => l10n.tarotSuitPentaclesTheme,
  };
}
