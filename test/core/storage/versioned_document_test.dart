import 'package:day_board/core/storage/key_value_store.dart';
import 'package:day_board/core/storage/shared_preferences_store.dart';
import 'package:day_board/core/storage/versioned_document.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class _MemoryStore implements KeyValueStore {
  final Map<String, String> values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> remove(String key) async {
    values.remove(key);
  }

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SharedPreferencesKeyValueStore', () {
    test('writes, reads and removes values', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final store = await SharedPreferencesKeyValueStore.create();

      expect(await store.read('missing'), isNull);

      await store.write('profile', 'value');
      expect(await store.read('profile'), 'value');

      await store.remove('profile');
      expect(await store.read('profile'), isNull);
    });
  });

  group('VersionedDocument', () {
    test('round-trips a map with the current version', () {
      final encoded = VersionedDocument.encode(<String, Object>{'name': 'day'});

      expect(
        VersionedDocument.decodeMap(encoded),
        <String, dynamic>{'name': 'day'},
      );
    });

    test('returns null for missing, empty or corrupt documents', () {
      expect(VersionedDocument.decodeMap(null), isNull);
      expect(VersionedDocument.decodeMap(''), isNull);
      expect(VersionedDocument.decodeMap('not json'), isNull);
      expect(VersionedDocument.decodeMap('[]'), isNull);
      expect(VersionedDocument.decodeMap('{"version":1}'), isNull);
    });

    test('returns null for an unknown version', () {
      final encoded = VersionedDocument.encode(
        <String, Object>{'name': 'day'},
        version: VersionedDocument.currentVersion + 1,
      );

      expect(VersionedDocument.decodeMap(encoded), isNull);
    });
  });

  group('VersionedDocumentStore', () {
    test('reads and writes documents through the key-value store', () async {
      final store = _MemoryStore();
      final documents = VersionedDocumentStore(store);

      expect(await documents.read('profile'), isNull);

      await documents.write('profile', <String, dynamic>{'name': 'day'});
      expect(
        await documents.read('profile'),
        <String, dynamic>{'name': 'day'},
      );

      await documents.remove('profile');
      expect(await documents.read('profile'), isNull);
    });

    test('ignores a corrupt document', () async {
      final store = _MemoryStore()..values['profile'] = 'not json';
      final documents = VersionedDocumentStore(store);

      expect(await documents.read('profile'), isNull);
    });
  });
}
