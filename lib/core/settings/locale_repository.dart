import 'package:day_board/core/storage/key_value_store.dart';

/// Persists the user's interface language.
abstract interface class LocaleRepository {
  Future<String?> read();

  Future<void> write(String languageCode);
}

final class LocalLocaleRepository implements LocaleRepository {
  const LocalLocaleRepository(this._store);

  static const String _key = 'locale';

  final KeyValueStore _store;

  @override
  Future<String?> read() async {
    try {
      final value = await _store.read(_key);
      return value == 'ru' || value == 'en' ? value : null;
    } on Object {
      return null;
    }
  }

  @override
  Future<void> write(String languageCode) async {
    try {
      await _store.write(_key, languageCode);
    } on Object {
      // A language preference is not worth blocking the UI for.
    }
  }
}
