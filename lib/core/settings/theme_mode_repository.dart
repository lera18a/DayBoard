import 'package:day_board/core/storage/key_value_store.dart';
import 'package:material_ui/material_ui.dart';

/// Persists the user's preferred brightness mode.
abstract interface class ThemeModeRepository {
  Future<ThemeMode> read();

  Future<void> write(ThemeMode mode);
}

final class LocalThemeModeRepository implements ThemeModeRepository {
  const LocalThemeModeRepository(this._store);

  static const String _key = 'theme-mode';

  final KeyValueStore _store;

  @override
  Future<ThemeMode> read() async {
    try {
      final value = await _store.read(_key);
      return switch (value) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
    } on Object {
      return ThemeMode.system;
    }
  }

  @override
  Future<void> write(ThemeMode mode) async {
    try {
      await _store.write(_key, mode.name);
    } on Object {
      // A theme preference is not worth blocking the UI for.
    }
  }
}
