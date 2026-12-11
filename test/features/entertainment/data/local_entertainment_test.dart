import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/domain/zodiac_sign.dart';
import 'package:day_board/core/storage/key_value_store.dart';
import 'package:day_board/core/storage/versioned_document.dart';
import 'package:day_board/features/entertainment/data/local_entertainment_repository.dart';
import 'package:day_board/features/entertainment/data/local_horoscope_cache.dart';
import 'package:day_board/features/entertainment/domain/entertainment_snapshot.dart';
import 'package:day_board/features/entertainment/domain/horoscope.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/in_memory_key_value_store.dart';

final class _ThrowingStore implements KeyValueStore {
  @override
  Future<String?> read(String key) async => throw StateError('read failed');

  @override
  Future<void> remove(String key) async => throw StateError('remove failed');

  @override
  Future<void> write(String key, String value) async =>
      throw StateError('write failed');
}

void main() {
  final date = DateOnly(2026, 12, 11);
  final horoscope = Horoscope(
    sign: ZodiacSign.sagittarius,
    date: date,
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
    isDemo: false,
    translationFallback: false,
  );

  group('LocalEntertainmentRepository', () {
    test('saves and restores a snapshot', () async {
      final repository = LocalEntertainmentRepository(
        VersionedDocumentStore(InMemoryKeyValueStore()),
      );
      final snapshot = EntertainmentSnapshot(
        tarot: TarotDraw(
          date: date,
          cardId: 'major-0',
          drawnAt: DateTime.utc(2026, 12, 11, 10),
        ),
        dice: DiceRoll(
          date: date,
          value: 4,
          rolledAt: DateTime.utc(2026, 12, 11, 10),
        ),
      );

      expect((await repository.save(snapshot)).isRight(), isTrue);

      final result = await repository.read();
      result.fold(
        (failure) => fail('Expected success, got $failure'),
        (restored) {
          expect(restored.tarot?.cardId, 'major-0');
          expect(restored.dice?.value, 4);
        },
      );
    });

    test('returns an empty snapshot for corrupt data', () async {
      final repository = LocalEntertainmentRepository(
        VersionedDocumentStore(
          InMemoryKeyValueStore(<String, String>{
            'entertainment': 'not json',
          }),
        ),
      );

      final result = await repository.read();
      result.fold(
        (failure) => fail('Expected success, got $failure'),
        (snapshot) {
          expect(snapshot.tarot, isNull);
          expect(snapshot.dice, isNull);
        },
      );
    });

    test('maps storage failures', () async {
      final repository = LocalEntertainmentRepository(
        VersionedDocumentStore(_ThrowingStore()),
      );

      final result = await repository.read();
      result.fold(
        (failure) => expect(failure, isA<StorageFailure>()),
        (snapshot) => fail('Expected failure, got $snapshot'),
      );
    });
  });

  group('LocalHoroscopeCache', () {
    test('writes and reads by sign, date and language', () async {
      final cache = LocalHoroscopeCache(
        VersionedDocumentStore(InMemoryKeyValueStore()),
      );

      await cache.write(horoscope);

      final hit = await cache.read(
        sign: ZodiacSign.sagittarius,
        date: date,
        language: 'ru',
      );
      hit.fold(
        (failure) => fail('Expected success, got $failure'),
        (value) => expect(value?.prediction, 'Prediction'),
      );

      final miss = await cache.read(
        sign: ZodiacSign.leo,
        date: date,
        language: 'ru',
      );
      miss.fold(
        (failure) => fail('Expected success, got $failure'),
        (value) => expect(value, isNull),
      );
    });

    test('ignores corrupt cache entries', () async {
      final cache = LocalHoroscopeCache(
        VersionedDocumentStore(
          InMemoryKeyValueStore(<String, String>{
            'horoscope-cache': 'not json',
          }),
        ),
      );

      final result = await cache.read(
        sign: ZodiacSign.sagittarius,
        date: date,
        language: 'ru',
      );
      result.fold(
        (failure) => fail('Expected success, got $failure'),
        (value) => expect(value, isNull),
      );
    });
  });
}
