import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/domain/zodiac_sign.dart';
import 'package:day_board/core/storage/versioned_document.dart';
import 'package:day_board/features/entertainment/domain/entertainment_repository.dart';
import 'package:day_board/features/entertainment/domain/horoscope.dart';
import 'package:fpdart/fpdart.dart';

final class LocalHoroscopeCache implements HoroscopeCacheRepository {
  const LocalHoroscopeCache(this._documents);

  static const String _documentKey = 'horoscope-cache-v2';
  static const int _maxEntries = 120;

  final VersionedDocumentStore _documents;

  static String keyFor({
    required ZodiacSign sign,
    required DateOnly date,
    required String language,
  }) {
    return '${sign.name}|${date.iso}|$language';
  }

  @override
  Future<Either<AppFailure, Horoscope?>> read({
    required ZodiacSign sign,
    required DateOnly date,
    required String language,
  }) async {
    try {
      final document = await _documents.read(_documentKey);
      final entries = document?['entries'];
      if (entries is! Map) {
        return const Right<AppFailure, Horoscope?>(null);
      }
      final raw = entries[keyFor(sign: sign, date: date, language: language)];
      if (raw is! Map) {
        return const Right<AppFailure, Horoscope?>(null);
      }
      return Right<AppFailure, Horoscope?>(
        Horoscope.fromJson(Map<String, dynamic>.from(raw)),
      );
    } on FormatException {
      return const Right<AppFailure, Horoscope?>(null);
    } on ArgumentError {
      return const Right<AppFailure, Horoscope?>(null);
    } on Object catch (error, stackTrace) {
      return Left<AppFailure, Horoscope?>(
        StorageFailure(cause: error, stackTrace: stackTrace),
      );
    }
  }

  @override
  Future<Either<AppFailure, Unit>> write(Horoscope horoscope) async {
    try {
      final document = await _documents.read(_documentKey);
      final entries = <String, dynamic>{};
      final rawEntries = document?['entries'];
      if (rawEntries is Map) {
        for (final entry in rawEntries.entries) {
          if (entry.key is String) {
            entries[entry.key as String] = entry.value;
          }
        }
      }
      entries[keyFor(
        sign: horoscope.sign,
        date: horoscope.date,
        language: horoscope.language,
      )] = horoscope
          .toJson();
      while (entries.length > _maxEntries) {
        entries.remove(entries.keys.first);
      }
      await _documents.write(_documentKey, <String, dynamic>{
        'entries': entries,
      });
      return const Right<AppFailure, Unit>(unit);
    } on Object catch (error, stackTrace) {
      return Left<AppFailure, Unit>(
        StorageFailure(cause: error, stackTrace: stackTrace),
      );
    }
  }
}
