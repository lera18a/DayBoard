import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/features/entertainment/domain/entertainment_snapshot.dart';
import 'package:day_board/features/entertainment/domain/horoscope.dart';
import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/domain/zodiac_sign.dart';
import 'package:fpdart/fpdart.dart';

abstract interface class EntertainmentRepository {
  Future<Either<AppFailure, EntertainmentSnapshot>> read();

  Future<Either<AppFailure, Unit>> save(EntertainmentSnapshot snapshot);
}

abstract interface class HoroscopeCacheRepository {
  Future<Either<AppFailure, Horoscope?>> read({
    required ZodiacSign sign,
    required DateOnly date,
    required String language,
  });

  Future<Either<AppFailure, Unit>> write(Horoscope horoscope);
}
