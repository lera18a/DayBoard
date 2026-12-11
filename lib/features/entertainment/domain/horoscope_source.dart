import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/domain/zodiac_sign.dart';
import 'package:day_board/features/entertainment/domain/horoscope.dart';
import 'package:fpdart/fpdart.dart';

abstract interface class HoroscopeSource {
  Future<Either<AppFailure, Horoscope>> fetch({
    required ZodiacSign sign,
    required DateOnly date,
    required String language,
    required DateTime now,
  });
}
