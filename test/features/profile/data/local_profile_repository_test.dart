import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/storage/key_value_store.dart';
import 'package:day_board/core/storage/versioned_document.dart';
import 'package:day_board/features/profile/data/local_profile_repository.dart';
import 'package:day_board/features/profile/domain/interest.dart';
import 'package:day_board/features/profile/domain/user_profile.dart';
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
  final profile = UserProfile(
    name: 'Анна',
    birthDate: DateOnly(1996, 12, 11),
    interests: <Interest>{Interest.technology, Interest.science},
  );

  LocalProfileRepository repositoryWith(KeyValueStore store) {
    return LocalProfileRepository(VersionedDocumentStore(store));
  }

  test('returns null when no profile is saved', () async {
    final repository = repositoryWith(InMemoryKeyValueStore());

    final result = await repository.read();

    result.fold(
      (failure) => fail('Expected success, got $failure'),
      (value) => expect(value, isNull),
    );
  });

  test('saves, reads and clears a profile', () async {
    final store = InMemoryKeyValueStore();
    final repository = repositoryWith(store);

    final saveResult = await repository.save(profile);
    expect(saveResult.isRight(), isTrue);

    final readResult = await repository.read();
    readResult.fold(
      (failure) => fail('Expected success, got $failure'),
      (value) => expect(value, profile),
    );

    final clearResult = await repository.clear();
    expect(clearResult.isRight(), isTrue);

    final emptyResult = await repository.read();
    emptyResult.fold(
      (failure) => fail('Expected success, got $failure'),
      (value) => expect(value, isNull),
    );
  });

  test('ignores a corrupt document', () async {
    final store = InMemoryKeyValueStore(<String, String>{
      'profile': 'not json',
    });
    final repository = repositoryWith(store);

    final result = await repository.read();

    result.fold(
      (failure) => fail('Expected success, got $failure'),
      (value) => expect(value, isNull),
    );
  });

  test('ignores an unknown document version', () async {
    final store = InMemoryKeyValueStore(<String, String>{
      'profile': VersionedDocument.encode(
        profile.toJson(),
        version: VersionedDocument.currentVersion + 1,
      ),
    });
    final repository = repositoryWith(store);

    final result = await repository.read();

    result.fold(
      (failure) => fail('Expected success, got $failure'),
      (value) => expect(value, isNull),
    );
  });

  test('maps storage exceptions to StorageFailure', () async {
    final repository = repositoryWith(_ThrowingStore());

    final readResult = await repository.read();
    readResult.fold(
      (failure) => expect(failure, isA<StorageFailure>()),
      (value) => fail('Expected failure, got $value'),
    );

    final saveResult = await repository.save(profile);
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
