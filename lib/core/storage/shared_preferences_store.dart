import 'package:day_board/core/storage/key_value_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// [KeyValueStore] backed by browser localStorage on web and platform
/// preferences elsewhere.
final class SharedPreferencesKeyValueStore implements KeyValueStore {
  SharedPreferencesKeyValueStore(this._preferences);

  final SharedPreferences _preferences;

  static Future<SharedPreferencesKeyValueStore> create() async {
    final preferences = await SharedPreferences.getInstance();
    return SharedPreferencesKeyValueStore(preferences);
  }

  @override
  Future<String?> read(String key) async => _preferences.getString(key);

  @override
  Future<void> write(String key, String value) async {
    await _preferences.setString(key, value);
  }

  @override
  Future<void> remove(String key) async {
    await _preferences.remove(key);
  }
}
