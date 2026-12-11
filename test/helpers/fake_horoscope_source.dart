import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/domain/zodiac_sign.dart';
import 'package:day_board/features/entertainment/domain/horoscope.dart';
import 'package:day_board/features/entertainment/domain/horoscope_source.dart';
import 'package:fpdart/fpdart.dart';

final class FakeHoroscopeSource implements HoroscopeSource {
  FakeHoroscopeSource({this.horoscope});

  Horoscope? horoscope;
  AppFailure? failure;
  int calls = 0;
  ZodiacSign? lastSign;
  DateOnly? lastDate;
  String? lastLanguage;

  @override
  Future<Either<AppFailure, Horoscope>> fetch({
    required ZodiacSign sign,
    required DateOnly date,
    required String language,
    required DateTime now,
  }) async {
    calls += 1;
    lastSign = sign;
    lastDate = date;
    lastLanguage = language;
    final failure = this.failure;
    if (failure != null) {
      return Left<AppFailure, Horoscope>(failure);
    }
    final value = horoscope;
    if (value != null) {
      return Right<AppFailure, Horoscope>(value);
    }
    return Right<AppFailure, Horoscope>(
      Horoscope(
        sign: sign,
        date: date,
        language: language,
        prediction: 'Prediction',
        theme: 'career',
        rating: 4,
        luckyColor: 'Gold',
        luckyNumber: 7,
        compatibleSign: 'leo',
        moonPhase: 'New moon',
        moonPhaseEffect: 'Calm',
        fetchedAt: now.toUtc(),
        isDemo: false,
        translationFallback: false,
      ),
    );
  }
}
