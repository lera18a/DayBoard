import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/domain/zodiac_sign.dart';
import 'package:day_board/features/entertainment/domain/entertainment_repository.dart';
import 'package:day_board/features/entertainment/domain/entertainment_snapshot.dart';
import 'package:day_board/features/entertainment/domain/horoscope.dart';
import 'package:fpdart/fpdart.dart';

final class FakeEntertainmentRepository implements EntertainmentRepository {
  FakeEntertainmentRepository({this.snapshot = const EntertainmentSnapshot()});

  EntertainmentSnapshot snapshot;
  AppFailure? readFailure;
  AppFailure? saveFailure;
  int saveCalls = 0;

  @override
  Future<Either<AppFailure, EntertainmentSnapshot>> read() async {
    final failure = readFailure;
    if (failure != null) {
      return Left<AppFailure, EntertainmentSnapshot>(failure);
    }
    return Right<AppFailure, EntertainmentSnapshot>(snapshot);
  }

  @override
  Future<Either<AppFailure, Unit>> save(
    EntertainmentSnapshot snapshot,
  ) async {
    saveCalls += 1;
    final failure = saveFailure;
    if (failure != null) {
      return Left<AppFailure, Unit>(failure);
    }
    this.snapshot = snapshot;
    return const Right<AppFailure, Unit>(unit);
  }
}

final class FakeHoroscopeCache implements HoroscopeCacheRepository {
  FakeHoroscopeCache({Map<String, Horoscope>? entries})
    : entries = entries ?? <String, Horoscope>{};

  final Map<String, Horoscope> entries;
  AppFailure? readFailure;
  AppFailure? writeFailure;
  int writeCalls = 0;

  String _key(ZodiacSign sign, DateOnly date, String language) {
    return '${sign.name}|${date.iso}|$language';
  }

  @override
  Future<Either<AppFailure, Horoscope?>> read({
    required ZodiacSign sign,
    required DateOnly date,
    required String language,
  }) async {
    final failure = readFailure;
    if (failure != null) {
      return Left<AppFailure, Horoscope?>(failure);
    }
    return Right<AppFailure, Horoscope?>(
      entries[_key(sign, date, language)],
    );
  }

  @override
  Future<Either<AppFailure, Unit>> write(Horoscope horoscope) async {
    writeCalls += 1;
    final failure = writeFailure;
    if (failure != null) {
      return Left<AppFailure, Unit>(failure);
    }
    entries[_key(horoscope.sign, horoscope.date, horoscope.language)] =
        horoscope;
    return const Right<AppFailure, Unit>(unit);
  }
}
