import 'dart:convert';

import 'package:day_board/core/storage/key_value_store.dart';

/// Versioned JSON document helpers.
///
/// Every repository writes `{"version": n, "data": {...}}` so a future schema
/// change can be detected instead of misread.
abstract final class VersionedDocument {
  static const int currentVersion = 1;

  static String encode(Object data, {int version = currentVersion}) {
    return jsonEncode(<String, Object?>{'version': version, 'data': data});
  }

  /// Returns the stored map or `null` for missing, corrupt or unknown-version
  /// documents.
  static Map<String, dynamic>? decodeMap(
    String? raw, {
    int version = currentVersion,
  }) {
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }
      if (decoded['version'] != version) {
        return null;
      }
      final data = decoded['data'];
      return data is Map<String, dynamic> ? data : null;
    } on FormatException {
      return null;
    }
  }
}

/// Reads and writes versioned JSON documents through a [KeyValueStore].
final class VersionedDocumentStore {
  const VersionedDocumentStore(this._store);

  final KeyValueStore _store;

  Future<Map<String, dynamic>?> read(String key) async {
    final raw = await _store.read(key);
    return VersionedDocument.decodeMap(raw);
  }

  Future<void> write(String key, Map<String, dynamic> data) {
    return _store.write(key, VersionedDocument.encode(data));
  }

  Future<void> remove(String key) => _store.remove(key);
}
