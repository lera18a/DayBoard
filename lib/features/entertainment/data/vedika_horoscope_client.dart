import 'package:day_board/core/config/app_config.dart';
import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/domain/zodiac_sign.dart';
import 'package:day_board/core/network/json_http_client.dart';
import 'package:day_board/features/entertainment/domain/horoscope.dart';
import 'package:day_board/features/entertainment/domain/horoscope_source.dart';
import 'package:fpdart/fpdart.dart';

final class VedikaHoroscopeClient implements HoroscopeSource {
  const VedikaHoroscopeClient({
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
    if (config.isVedikaDemo) {
      return const Left<AppFailure, Horoscope>(
        UnauthorizedFailure(),
      );
    }

    final base = Uri.parse(
      '${config.vedikaBaseUrl}/v2/daily/horoscope/${sign.name}',
    );
    final uri = base.replace(
      queryParameters: <String, String>{
        'date': date.iso,
        'lang': language,
      },
    );
    final headers = <String, String>{
      'Authorization': 'Bearer ${config.vedikaApiKey}',
    };

    final result = await httpClient.getJson(
      uri,
      headers: headers,
      timeout: config.requestTimeout,
    );

    return result.fold<Either<AppFailure, Horoscope>>(
      (failure) => Left<AppFailure, Horoscope>(failure),
      (data) {
        final payload = data['data'];
        if (payload is! Map) {
          return Left<AppFailure, Horoscope>(
            UnavailableFailure(
              cause: StateError('Expected horoscope data'),
            ),
          );
        }
        final map = Map<String, dynamic>.from(payload);
        final prediction = map['prediction'];
        final theme = map['theme'];
        final rating = map['rating'];
        final luckyColor = map['luckyColor'] ?? map['lucky_color'];
        final luckyNumber = map['luckyNumber'] ?? map['lucky_number'];
        final compatible = map['compatibleSign'] ?? map['compatibility'];
        final moonPhase = map['moonPhase'];
        final moonPhaseEffect = map['moonPhaseEffect'];
        final rawSign = map['sign'];
        final rawDate = map['date'];

        final parsedSign = rawSign is String
            ? _signByName(rawSign)
            : sign;
        final parsedDate = rawDate is String
            ? DateOnly.tryParse(rawDate)
            : null;

        if (prediction is! String ||
            theme is! String ||
            rating is! int ||
            luckyColor is! String ||
            luckyNumber is! int ||
            compatible is! String ||
            moonPhase is! String ||
            parsedSign == null) {
          return Left<AppFailure, Horoscope>(
            UnavailableFailure(
              cause: StateError('Invalid horoscope payload'),
            ),
          );
        }

        final meta = data['meta'];
        final translation = data['_translation'];
        final isDemo =
            config.isVedikaDemo ||
            (meta is Map &&
                (meta['sample'] == true ||
                    meta['contentMode'] == 'fixture' ||
                    meta['mode'] == 'sandbox'));
        final translationFallback =
            translation is Map &&
            translation['effectiveLanguage'] is String &&
            translation['effectiveLanguage'] != language;

        return Right<AppFailure, Horoscope>(
          Horoscope(
            sign: parsedSign,
            date: parsedDate ?? date,
            language: language,
            prediction: prediction,
            theme: theme,
            rating: rating,
            luckyColor: luckyColor,
            luckyNumber: luckyNumber,
            compatibleSign: compatible,
            moonPhase: moonPhase,
            moonPhaseEffect: moonPhaseEffect is String
                ? moonPhaseEffect
                : '',
            fetchedAt: now.toUtc(),
            isDemo: isDemo,
            translationFallback: translationFallback,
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
