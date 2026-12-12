import 'package:day_board/core/settings/theme_cubit.dart';
import 'package:day_board/core/settings/theme_mode_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/in_memory_key_value_store.dart';

void main() {
  test('theme mode repository defaults to system and persists a choice', () async {
    final store = InMemoryKeyValueStore();
    final repository = LocalThemeModeRepository(store);

    expect(await repository.read(), ThemeMode.system);

    await repository.write(ThemeMode.dark);
    expect(await repository.read(), ThemeMode.dark);

    await repository.write(ThemeMode.light);
    expect(await repository.read(), ThemeMode.light);
  });

  test('theme cubit loads and toggles the stored mode', () async {
    final store = InMemoryKeyValueStore();
    final repository = LocalThemeModeRepository(store);
    await repository.write(ThemeMode.dark);
    final cubit = ThemeCubit(repository);
    addTearDown(cubit.close);

    await cubit.load();
    expect(cubit.state, ThemeMode.dark);

    cubit.toggle(Brightness.dark);
    expect(cubit.state, ThemeMode.light);
    await Future<void>.delayed(Duration.zero);
    expect(await repository.read(), ThemeMode.light);
  });
}
