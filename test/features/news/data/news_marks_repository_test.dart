import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/storage/key_value_store.dart';
import 'package:day_board/core/storage/versioned_document.dart';
import 'package:day_board/features/news/data/local_news_marks_repository.dart';
import 'package:day_board/features/news/domain/news_mark.dart';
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
  final mark = NewsMark(
    articleId: 'article-1',
    signal: NewsSignal.like,
    categories: const <String>['technology'],
    createdAt: DateTime.utc(2026, 12, 11, 10),
  );

  LocalNewsMarksRepository repositoryWith(KeyValueStore store) {
    return LocalNewsMarksRepository(VersionedDocumentStore(store));
  }

  test('returns an empty list when no marks are stored', () async {
    final result = await repositoryWith(InMemoryKeyValueStore()).readAll();

    result.fold(
      (failure) => fail('Expected success, got $failure'),
      (marks) => expect(marks, isEmpty),
    );
  });

  test('saves and restores marks', () async {
    final repository = repositoryWith(InMemoryKeyValueStore());

    expect((await repository.saveAll(<NewsMark>[mark])).isRight(), isTrue);

    final result = await repository.readAll();
    result.fold(
      (failure) => fail('Expected success, got $failure'),
      (marks) => expect(marks, <NewsMark>[mark]),
    );
  });

  test('skips malformed marks', () async {
    final repository = repositoryWith(
      InMemoryKeyValueStore(<String, String>{
        'news-marks': VersionedDocument.encode(<String, dynamic>{
          'marks': <Map<String, dynamic>>[
            mark.toJson(),
            <String, dynamic>{'articleId': 'bad'},
          ],
        }),
      }),
    );

    final result = await repository.readAll();
    result.fold(
      (failure) => fail('Expected success, got $failure'),
      (marks) => expect(marks, <NewsMark>[mark]),
    );
  });

  test('clears marks', () async {
    final store = InMemoryKeyValueStore();
    final repository = repositoryWith(store);
    await repository.saveAll(<NewsMark>[mark]);

    expect((await repository.clear()).isRight(), isTrue);

    final result = await repository.readAll();
    result.fold(
      (failure) => fail('Expected success, got $failure'),
      (marks) => expect(marks, isEmpty),
    );
  });

  test('maps storage failures', () async {
    final repository = repositoryWith(_ThrowingStore());

    final readResult = await repository.readAll();
    readResult.fold(
      (failure) => expect(failure, isA<StorageFailure>()),
      (marks) => fail('Expected failure, got $marks'),
    );

    final saveResult = await repository.saveAll(<NewsMark>[mark]);
    saveResult.fold(
      (failure) => expect(failure, isA<StorageFailure>()),
      (value) => fail('Expected failure, got $value'),
    );

    final clearResult = await repository.clear();
    clearResult.fold(
      (failure) => expect(failure, isA<StorageFailure>()),
      (value) => fail('Expected failure, got $value'),
    );
  });
}
