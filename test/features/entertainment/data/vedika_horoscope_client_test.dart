import 'package:day_board/core/config/app_config.dart';
import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/domain/zodiac_sign.dart';
import 'package:day_board/features/entertainment/data/vedika_horoscope_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import '../../../helpers/fake_json_http_client.dart';

Map<String, dynamic> horoscopeJson({
  bool sample = false,
  String effectiveLanguage = 'ru',
}) {
  return <String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'sign': 'sagittarius',
      'date': '2026-12-11',
      'prediction': 'Сегодня хороший день',
      'theme': 'карьера',
      'rating': 4,
      'luckyColor': 'Золотой',
      'luckyNumber': 7,
      'compatibleSign': 'leo',
      'moonPhase': 'Новолуние',
      'moonPhaseEffect': 'Спокойный ритм',
    },
    'meta': <String, dynamic>{
      'contentMode': sample ? 'fixture' : 'live',
      'sample': sample,
    },
    '_translation': <String, dynamic>{
      'effectiveLanguage': effectiveLanguage,
      'complete': true,
    },
  };
}

void main() {
  const productionConfig = AppConfig(
    currentsApiKey: 'news',
    vedikaApiKey: 'vedika',
  );
  const demoConfig = AppConfig(currentsApiKey: '', vedikaApiKey: '');
  final now = DateTime.utc(2026, 12, 11, 10);

  test('requests production with date, language and bearer auth', () async {
    final http = FakeJsonHttpClient((uri, headers) async {
      return Right<AppFailure, Map<String, dynamic>>(horoscopeJson());
    });
    final client = VedikaHoroscopeClient(
      httpClient: http,
      config: productionConfig,
    );

    final result = await client.fetch(
      sign: ZodiacSign.sagittarius,
      date: DateOnly(2026, 12, 11),
      language: 'ru',
      now: now,
    );

    expect(http.lastUri?.path, '/v2/daily/horoscope/sagittarius');
    expect(http.lastUri?.queryParameters['date'], '2026-12-11');
    expect(http.lastUri?.queryParameters['lang'], 'ru');
    expect(http.lastHeaders?['Authorization'], 'Bearer vedika');

    result.fold(
      (failure) => fail('Expected success, got $failure'),
      (horoscope) {
        expect(horoscope.prediction, 'Сегодня хороший день');
        expect(horoscope.rating, 4);
        expect(horoscope.isDemo, isFalse);
        expect(horoscope.translationFallback, isFalse);
      },
    );
  });

  test('does not request without a key', () async {
    final http = FakeJsonHttpClient((uri, headers) async {
      fail('The HTTP client must not be called without a key');
    });
    final client = VedikaHoroscopeClient(
      httpClient: http,
      config: demoConfig,
    );

    final result = await client.fetch(
      sign: ZodiacSign.leo,
      date: DateOnly(2026, 12, 11),
      language: 'ru',
      now: now,
    );

    result.fold(
      (failure) => expect(failure, isA<UnauthorizedFailure>()),
      (horoscope) => fail('Expected failure, got $horoscope'),
    );
    expect(http.calls, 0);
  });

  test('exposes translation fallback', () async {
    final http = FakeJsonHttpClient((uri, headers) async {
      return Right<AppFailure, Map<String, dynamic>>(
        horoscopeJson(effectiveLanguage: 'en'),
      );
    });
    final client = VedikaHoroscopeClient(
      httpClient: http,
      config: productionConfig,
    );

    final result = await client.fetch(
      sign: ZodiacSign.leo,
      date: DateOnly(2026, 12, 11),
      language: 'ru',
      now: now,
    );

    result.fold(
      (failure) => fail('Expected success, got $failure'),
      (horoscope) => expect(horoscope.translationFallback, isTrue),
    );
  });

  test('passes through payment and network failures', () async {
    for (final failure in <AppFailure>[
      const PaymentRequiredFailure(),
      const NetworkFailure(),
    ]) {
      final http = FakeJsonHttpClient((uri, headers) async {
        return Left<AppFailure, Map<String, dynamic>>(failure);
      });
      final client = VedikaHoroscopeClient(
        httpClient: http,
        config: productionConfig,
      );

      final result = await client.fetch(
        sign: ZodiacSign.leo,
        date: DateOnly(2026, 12, 11),
        language: 'ru',
        now: now,
      );
      result.fold(
        (returned) => expect(returned.runtimeType, failure.runtimeType),
        (horoscope) => fail('Expected failure, got $horoscope'),
      );
    }
  });

  test('rejects an invalid payload', () async {
    final http = FakeJsonHttpClient((uri, headers) async {
      return const Right<AppFailure, Map<String, dynamic>>(
        <String, dynamic>{'success': false},
      );
    });
    final client = VedikaHoroscopeClient(
      httpClient: http,
      config: productionConfig,
    );

    final result = await client.fetch(
      sign: ZodiacSign.leo,
      date: DateOnly(2026, 12, 11),
      language: 'ru',
      now: now,
    );

    result.fold(
      (failure) => expect(failure, isA<UnavailableFailure>()),
      (horoscope) => fail('Expected failure, got $horoscope'),
    );
  });
}
