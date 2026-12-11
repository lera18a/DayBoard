import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/domain/zodiac_sign.dart';
import 'package:day_board/features/entertainment/domain/affirmation.dart';
import 'package:day_board/features/entertainment/domain/entertainment_snapshot.dart';
import 'package:day_board/features/entertainment/domain/horoscope.dart';
import 'package:day_board/features/entertainment/domain/tarot_card.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tarot deck has 78 unique upright cards', () {
    expect(TarotDeck.cards, hasLength(78));
    expect(
      TarotDeck.cards.map((card) => card.id).toSet(),
      hasLength(78),
    );
    expect(
      TarotDeck.cards.where((card) => card.arcana == TarotArcana.major),
      hasLength(22),
    );
    expect(
      TarotDeck.cards.where((card) => card.arcana == TarotArcana.minor),
      hasLength(56),
    );
    expect(TarotDeck.byId('major-0'), isNotNull);
    expect(TarotDeck.byId('minor-wands-ace'), isNotNull);
  });

  test('affirmation index is deterministic and bounded', () {
    final date = DateTime(2026, 12, 11);
    final first = affirmationIndex(date, ZodiacSign.sagittarius.name, 12);
    final second = affirmationIndex(date, ZodiacSign.sagittarius.name, 12);

    expect(first, second);
    expect(first, inInclusiveRange(0, 11));
    expect(
      affirmationIndex(date, ZodiacSign.leo.name, 12),
      inInclusiveRange(0, 11),
    );
  });

  test('horoscope round-trips through JSON', () {
    final horoscope = Horoscope(
      sign: ZodiacSign.sagittarius,
      date: DateOnly(2026, 12, 11),
      language: 'ru',
      prediction: 'Prediction',
      theme: 'career',
      rating: 4,
      luckyColor: 'Gold',
      luckyNumber: 7,
      compatibleSign: 'leo',
      moonPhase: 'New moon',
      moonPhaseEffect: 'Calm',
      fetchedAt: DateTime.utc(2026, 12, 11, 10),
      isDemo: true,
      translationFallback: false,
    );

    expect(Horoscope.fromJson(horoscope.toJson()), horoscope);
  });

  test('entertainment snapshot round-trips and skips invalid entries', () {
    final draw = TarotDraw(
      date: DateOnly(2026, 12, 11),
      cardId: 'major-0',
      drawnAt: DateTime.utc(2026, 12, 11, 10),
    );
    final roll = DiceRoll(
      date: DateOnly(2026, 12, 11),
      value: 4,
      rolledAt: DateTime.utc(2026, 12, 11, 10),
    );
    final snapshot = EntertainmentSnapshot(tarot: draw, dice: roll);

    expect(
      EntertainmentSnapshot.fromJson(snapshot.toJson()).tarot?.cardId,
      'major-0',
    );
    expect(
      EntertainmentSnapshot.fromJson(snapshot.toJson()).dice?.value,
      4,
    );

    final invalid = EntertainmentSnapshot.fromJson(<String, dynamic>{
      'tarot': <String, dynamic>{'date': 'bad'},
      'dice': <String, dynamic>{'date': 'bad', 'value': 9},
    });
    expect(invalid.tarot, isNull);
    expect(invalid.dice, isNull);
  });
}
