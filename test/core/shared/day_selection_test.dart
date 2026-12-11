import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/shared/day_selection/day_selection_cubit.dart';
import 'package:day_board/core/shared/day_selection/local_selected_day_repository.dart';
import 'package:day_board/core/storage/key_value_store.dart';
import 'package:day_board/core/storage/versioned_document.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_selected_day_repository.dart';
import '../../helpers/fixed_clock.dart';
import '../../helpers/in_memory_key_value_store.dart';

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
  group('LocalSelectedDayRepository', () {
    test('returns null when nothing is stored', () async {
      final repository = LocalSelectedDayRepository(
        VersionedDocumentStore(InMemoryKeyValueStore()),
      );

      final result = await repository.read();

      result.fold(
        (failure) => fail('Expected success, got $failure'),
        (value) => expect(value, isNull),
      );
    });

    test('saves and restores a date', () async {
      final store = InMemoryKeyValueStore();
      final repository = LocalSelectedDayRepository(
        VersionedDocumentStore(store),
      );

      expect((await repository.save(DateOnly(2026, 12, 5))).isRight(), isTrue);

      final result = await repository.read();
      result.fold(
        (failure) => fail('Expected success, got $failure'),
        (value) => expect(value, DateOnly(2026, 12, 5)),
      );
    });

    test('ignores corrupt or invalid dates', () async {
      final corrupt = LocalSelectedDayRepository(
        VersionedDocumentStore(
          InMemoryKeyValueStore(<String, String>{
            'selected-day': 'not json',
          }),
        ),
      );
      final invalid = LocalSelectedDayRepository(
        VersionedDocumentStore(
          InMemoryKeyValueStore(<String, String>{
            'selected-day': VersionedDocument.encode(<String, dynamic>{
              'date': '2026-02-30',
            }),
          }),
        ),
      );

      for (final repository in <LocalSelectedDayRepository>[
        corrupt,
        invalid,
      ]) {
        final result = await repository.read();
        result.fold(
          (failure) => fail('Expected success, got $failure'),
          (value) => expect(value, isNull),
        );
      }
    });

    test('maps storage failures', () async {
      final repository = LocalSelectedDayRepository(
        VersionedDocumentStore(_ThrowingStore()),
      );

      final readResult = await repository.read();
      expect(readResult.isLeft(), isTrue);

      final saveResult = await repository.save(DateOnly(2026, 12, 5));
      saveResult.fold(
        (failure) => expect(failure, isA<StorageFailure>()),
        (value) => fail('Expected failure, got $value'),
      );
    });
  });

  group('DaySelectionCubit', () {
    final clock = FixedClock(DateTime(2026, 12, 11, 10));

    test('starts from today and restores a saved date', () async {
      final repository = FakeSelectedDayRepository(
        storedDate: DateOnly(2026, 12, 5),
      );
      final cubit = DaySelectionCubit(repository: repository, clock: clock);

      expect(cubit.state, DateOnly(2026, 12, 11));

      final restored = cubit.stream.firstWhere(
        (date) => date == DateOnly(2026, 12, 5),
      );
      await cubit.load();
      expect(await restored, DateOnly(2026, 12, 5));
    });

    test('keeps today when loading fails', () async {
      final repository = FakeSelectedDayRepository()
        ..readFailure = const StorageFailure();
      final cubit = DaySelectionCubit(repository: repository, clock: clock);

      await cubit.load();

      expect(cubit.state, DateOnly(2026, 12, 11));
    });

    test('selects and persists a date', () async {
      final repository = FakeSelectedDayRepository();
      final cubit = DaySelectionCubit(repository: repository, clock: clock);

      await cubit.select(DateOnly(2026, 12, 5));

      expect(cubit.state, DateOnly(2026, 12, 5));
      expect(repository.storedDate, DateOnly(2026, 12, 5));
      expect(repository.saveCalls, 1);
    });

    test('does not save an unchanged date', () async {
      final repository = FakeSelectedDayRepository();
      final cubit = DaySelectionCubit(repository: repository, clock: clock);

      await cubit.select(DateOnly(2026, 12, 11));

      expect(repository.saveCalls, 0);
    });
  });
}
