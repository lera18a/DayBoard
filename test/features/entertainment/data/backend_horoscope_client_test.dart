import 'package:day_board/core/config/app_config.dart';
import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/domain/zodiac_sign.dart';
import 'package:day_board/features/entertainment/data/backend_horoscope_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import '../../../helpers/fake_json_http_client.dart';

void main() {
  const config = AppConfig(
    currentsApiKey: '',
    horoscopeBackendUrl: 'http://localhost:8082',
  );
  final now = DateTime.utc(2026, 12, 12, 9);

  test('requests the sign and language from the backend', () async {
    final http = FakeJsonHttpClient((uri, headers) async {
      return Right<AppFailure, Map<String, dynamic>>(<String, dynamic>{
        'sign': 'leo',
        'date': '2026-12-12',
        'period': 'daily',
        'horoscope': 'Сегодня Львы могут взять на себя новую роль.',
        'sourceLanguage': 'en',
        'translated': true,
      });
    });
    final client = BackendHoroscopeClient(httpClient: http, config: config);

    final result = await client.fetch(
      sign: ZodiacSign.leo,
      date: DateOnly(2026, 12, 12),
      language: 'ru',
      now: now,
    );

    expect(http.lastUri?.toString(), contains('/api/horoscope'));
    expect(http.lastUri?.queryParameters['sign'], 'leo');
    expect(http.lastUri?.queryParameters['lang'], 'ru');

    result.fold((failure) => fail('Expected success, got $failure'), (
      horoscope,
    ) {
      expect(horoscope.sign, ZodiacSign.leo);
      expect(horoscope.date, DateOnly(2026, 12, 12));
      expect(horoscope.language, 'ru');
      expect(horoscope.prediction, contains('Львы'));
      expect(horoscope.translationFallback, isFalse);
      expect(horoscope.period, 'daily');
    });
  });

  test('marks the English fallback when translation failed', () async {
    final http = FakeJsonHttpClient((uri, headers) async {
      return Right<AppFailure, Map<String, dynamic>>(<String, dynamic>{
        'sign': 'leo',
        'date': '2026-12-12',
        'period': 'daily',
        'horoscope': 'Leos may take on a new role today.',
        'translated': false,
        'warning': 'translation_unavailable',
      });
    });
    final client = BackendHoroscopeClient(httpClient: http, config: config);

    final result = await client.fetch(
      sign: ZodiacSign.leo,
      date: DateOnly(2026, 12, 12),
      language: 'ru',
      now: now,
    );

    result.fold((failure) => fail('Expected success, got $failure'), (
      horoscope,
    ) {
      expect(horoscope.translationFallback, isTrue);
      expect(horoscope.prediction, contains('Leos'));
    });
  });

  test('does not flag a fallback for English responses', () async {
    final http = FakeJsonHttpClient((uri, headers) async {
      return Right<AppFailure, Map<String, dynamic>>(<String, dynamic>{
        'horoscope': 'A calm day.',
        'translated': false,
      });
    });
    final client = BackendHoroscopeClient(httpClient: http, config: config);

    final result = await client.fetch(
      sign: ZodiacSign.leo,
      date: DateOnly(2026, 12, 12),
      language: 'en',
      now: now,
    );

    result.fold((failure) => fail('Expected success, got $failure'), (
      horoscope,
    ) {
      expect(horoscope.translationFallback, isFalse);
      expect(horoscope.date, DateOnly(2026, 12, 12));
    });
  });

  test('returns a failure for an empty prediction', () async {
    final http = FakeJsonHttpClient((uri, headers) async {
      return const Right<AppFailure, Map<String, dynamic>>(<String, dynamic>{
        'horoscope': '   ',
      });
    });
    final client = BackendHoroscopeClient(httpClient: http, config: config);

    final result = await client.fetch(
      sign: ZodiacSign.leo,
      date: DateOnly(2026, 12, 12),
      language: 'ru',
      now: now,
    );

    expect(result.isLeft(), isTrue);
    result.fold(
      (failure) => expect(failure, isA<UnavailableFailure>()),
      (horoscope) => fail('Expected a failure'),
    );
  });

  test('propagates transport failures', () async {
    final http = FakeJsonHttpClient((uri, headers) async {
      return const Left<AppFailure, Map<String, dynamic>>(NetworkFailure());
    });
    final client = BackendHoroscopeClient(httpClient: http, config: config);

    final result = await client.fetch(
      sign: ZodiacSign.leo,
      date: DateOnly(2026, 12, 12),
      language: 'ru',
      now: now,
    );

    expect(result.isLeft(), isTrue);
    result.fold(
      (failure) => expect(failure, isA<NetworkFailure>()),
      (horoscope) => fail('Expected a failure'),
    );
  });
}
