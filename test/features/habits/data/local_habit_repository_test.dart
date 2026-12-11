import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/storage/key_value_store.dart';
import 'package:day_board/core/storage/versioned_document.dart';
import 'package:day_board/features/habits/data/local_habit_repository.dart';
import 'package:day_board/features/habits/domain/habit.dart';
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
  final habit = Habit(
    id: 'habit-1',
    title: 'Читать',
    createdAt: DateOnly(2026, 12, 1),
    completions: <DateOnly>{DateOnly(2026, 12, 5)},
  );

  LocalHabitRepository repositoryWith(KeyValueStore store) {
    return LocalHabitRepository(VersionedDocumentStore(store));
  }

  test('returns an empty list when nothing is stored', () async {
    final result = await repositoryWith(InMemoryKeyValueStore()).readAll();

    result.fold(
      (failure) => fail('Expected success, got $failure'),
      (habits) => expect(habits, isEmpty),
    );
  });

  test('saves and restores habits', () async {
    final repository = repositoryWith(InMemoryKeyValueStore());

    expect((await repository.saveAll(<Habit>[habit])).isRight(), isTrue);

    final result = await repository.readAll();
    result.fold(
      (failure) => fail('Expected success, got $failure'),
      (habits) => expect(habits, <Habit>[habit]),
    );
  });

  test('ignores a corrupt document', () async {
    final repository = repositoryWith(
      InMemoryKeyValueStore(<String, String>{'habits': 'not json'}),
    );

    final result = await repository.readAll();
    result.fold(
      (failure) => fail('Expected success, got $failure'),
      (habits) => expect(habits, isEmpty),
    );
  });

  test('skips malformed and duplicate habits', () async {
    final repository = repositoryWith(
      InMemoryKeyValueStore(<String, String>{
        'habits': VersionedDocument.encode(<String, dynamic>{
          'habits': <Map<String, dynamic>>[
            habit.toJson(),
            <String, dynamic>{
              'id': 'bad',
              'title': 'x',
              'createdAt': 'not-a-date',
              'completions': <String>[],
            },
            Habit(
              id: 'duplicate',
              title: ' читать ',
              createdAt: DateOnly(2026, 12, 1),
              completions: const <DateOnly>{},
            ).toJson(),
          ],
        }),
      }),
    );

    final result = await repository.readAll();
    result.fold(
      (failure) => fail('Expected success, got $failure'),
      (habits) => expect(habits, <Habit>[habit]),
    );
  });

  test('maps storage failures', () async {
    final repository = repositoryWith(_ThrowingStore());

    final readResult = await repository.readAll();
    readResult.fold(
      (failure) => expect(failure, isA<StorageFailure>()),
      (habits) => fail('Expected failure, got $habits'),
    );

    final saveResult = await repository.saveAll(<Habit>[habit]);
    saveResult.fold(
      (failure) => expect(failure, isA<StorageFailure>()),
      (value) => fail('Expected failure, got $value'),
    );
  });
}
