import 'package:day_board/core/config/app_config.dart';
import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/domain/zodiac_sign.dart';
import 'package:day_board/core/network/json_http_client.dart';
import 'package:day_board/features/entertainment/domain/horoscope.dart';
import 'package:day_board/features/entertainment/domain/horoscope_source.dart';
import 'package:fpdart/fpdart.dart';

/// Calls the local Java backend, which fetches FreeHoroscopeAPI and optionally
/// translates the text with LibreTranslate.
final class BackendHoroscopeClient implements HoroscopeSource {
  const BackendHoroscopeClient({
    required this.httpClient,
    required this.config,
  });

  final JsonHttpClient httpClient;
  final AppConfig config;

  @override
  Future<Either<AppFailure, Horoscope>> fetch({
    required ZodiacSign sign,
    required DateOnly date,
    required String language,
    required DateTime now,
  }) async {
    final base = Uri.parse('${config.horoscopeBackendUrl}/api/horoscope');
    final uri = base.replace(
      queryParameters: <String, String>{'sign': sign.name, 'lang': language},
    );
    final result = await httpClient.getJson(
      uri,
      timeout: config.requestTimeout,
    );

    return result.fold<Either<AppFailure, Horoscope>>(
      (failure) => Left<AppFailure, Horoscope>(failure),
      (data) {
        final prediction = data['horoscope'];
        if (prediction is! String || prediction.trim().isEmpty) {
          return Left<AppFailure, Horoscope>(
            UnavailableFailure(cause: StateError('Expected horoscope text')),
          );
        }
        final rawDate = data['date'];
        final parsedDate = rawDate is String
            ? DateOnly.tryParse(rawDate)
            : null;
        final rawSign = data['sign'];
        final parsedSign = rawSign is String ? _signByName(rawSign) : null;
        return Right<AppFailure, Horoscope>(
          Horoscope(
            sign: parsedSign ?? sign,
            date: parsedDate ?? date,
            language: language,
            prediction: prediction.trim(),
            fetchedAt: now.toUtc(),
            translationFallback: language == 'ru' && data['translated'] != true,
            period: data['period'] is String
                ? data['period'] as String
                : 'daily',
          ),
        );
      },
    );
  }

  ZodiacSign? _signByName(String name) {
    final normalized = name.trim().toLowerCase();
    for (final sign in ZodiacSign.values) {
      if (sign.name == normalized) {
        return sign;
      }
    }
    return null;
  }
}
