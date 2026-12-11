import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/storage/key_value_store.dart';
import 'package:day_board/core/storage/versioned_document.dart';
import 'package:day_board/features/calendar/data/local_calendar_repository.dart';
import 'package:day_board/features/calendar/domain/calendar_event.dart';
import 'package:day_board/features/calendar/domain/event_color.dart';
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
  final event = CalendarEvent(
    id: 'event-1',
    title: 'Встреча',
    date: DateOnly(2026, 12, 5),
    color: EventColor.purple,
    description: 'Детали',
    startMinutes: 600,
    endMinutes: 660,
  );

  LocalCalendarRepository repositoryWith(KeyValueStore store) {
    return LocalCalendarRepository(VersionedDocumentStore(store));
  }

  test('returns an empty list when nothing is stored', () async {
    final result = await repositoryWith(InMemoryKeyValueStore()).readAll();

    result.fold(
      (failure) => fail('Expected success, got $failure'),
      (events) => expect(events, isEmpty),
    );
  });

  test('saves and restores events', () async {
    final repository = repositoryWith(InMemoryKeyValueStore());

    expect((await repository.saveAll(<CalendarEvent>[event])).isRight(), isTrue);

    final result = await repository.readAll();
    result.fold(
      (failure) => fail('Expected success, got $failure'),
      (events) => expect(events, <CalendarEvent>[event]),
    );
  });

  test('ignores a corrupt document', () async {
    final repository = repositoryWith(
      InMemoryKeyValueStore(<String, String>{'events': 'not json'}),
    );

    final result = await repository.readAll();
    result.fold(
      (failure) => fail('Expected success, got $failure'),
      (events) => expect(events, isEmpty),
    );
  });

  test('skips invalid events and keeps valid ones', () async {
    final repository = repositoryWith(
      InMemoryKeyValueStore(<String, String>{
        'events': VersionedDocument.encode(<String, dynamic>{
          'events': <Map<String, dynamic>>[
            event.toJson(),
            <String, dynamic>{
              'id': 'bad',
              'title': 'x',
              'date': '2026-12-05',
              'color': 'unknown',
              'description': '',
              'startMinutes': null,
              'endMinutes': null,
            },
            <String, dynamic>{
              'id': 'invalid-time',
              'title': 'x',
              'date': '2026-12-05',
              'color': 'purple',
              'description': '',
              'startMinutes': 600,
              'endMinutes': 500,
            },
          ],
        }),
      }),
    );

    final result = await repository.readAll();
    result.fold(
      (failure) => fail('Expected success, got $failure'),
      (events) => expect(events, <CalendarEvent>[event]),
    );
  });

  test('maps storage failures', () async {
    final repository = repositoryWith(_ThrowingStore());

    final readResult = await repository.readAll();
    readResult.fold(
      (failure) => expect(failure, isA<StorageFailure>()),
      (events) => fail('Expected failure, got $events'),
    );

    final saveResult = await repository.saveAll(<CalendarEvent>[event]);
    saveResult.fold(
      (failure) => expect(failure, isA<StorageFailure>()),
      (value) => fail('Expected failure, got $value'),
    );
  });
}
