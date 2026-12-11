import 'package:flutter/foundation.dart';

enum TarotArcana { major, minor }

enum TarotSuit { wands, cups, swords, pentacles }

enum TarotRank {
  ace,
  two,
  three,
  four,
  five,
  six,
  seven,
  eight,
  nine,
  ten,
  page,
  knight,
  queen,
  king,
}

@immutable
final class TarotCard {
  const TarotCard.major(this.majorIndex)
    : arcana = TarotArcana.major,
      suit = null,
      rank = null;

  const TarotCard.minor(this.suit, this.rank)
    : arcana = TarotArcana.minor,
      majorIndex = null;

  final TarotArcana arcana;
  final int? majorIndex;
  final TarotSuit? suit;
  final TarotRank? rank;

  String get id {
    if (arcana == TarotArcana.major) {
      return 'major-$majorIndex';
    }
    return 'minor-${suit!.name}-${rank!.name}';
  }
}

abstract final class TarotDeck {
  static final List<TarotCard> cards = List<TarotCard>.unmodifiable(<TarotCard>[
    for (var index = 0; index < 22; index++) TarotCard.major(index),
    for (final suit in TarotSuit.values)
      for (final rank in TarotRank.values) TarotCard.minor(suit, rank),
  ]);

  static TarotCard? byId(String id) {
    for (final card in cards) {
      if (card.id == id) {
        return card;
      }
    }
    return null;
  }
}
