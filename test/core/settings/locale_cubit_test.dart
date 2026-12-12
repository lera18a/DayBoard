import 'package:day_board/core/settings/locale_cubit.dart';
import 'package:day_board/core/settings/locale_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/in_memory_key_value_store.dart';

void main() {
  test('locale repository ignores unsupported values and persists a choice', () async {
    final store = InMemoryKeyValueStore();
    final repository = LocalLocaleRepository(store);

    expect(await repository.read(), isNull);
    await store.write('locale', 'de');
    expect(await repository.read(), isNull);

    await repository.write('en');
    expect(await repository.read(), 'en');
  });

  test('locale cubit loads and switches language', () async {
    final store = InMemoryKeyValueStore();
    final repository = LocalLocaleRepository(store);
    await repository.write('en');
    final cubit = LocaleCubit(repository);
    addTearDown(cubit.close);

    await cubit.load();
    expect(cubit.state, const Locale('en'));

    cubit.setLanguage('ru');
    expect(cubit.state, const Locale('ru'));
    await Future<void>.delayed(Duration.zero);
    expect(await repository.read(), 'ru');
  });

  test('locale cubit starts with the requested fallback', () {
    final cubit = LocaleCubit(
      LocalLocaleRepository(InMemoryKeyValueStore()),
      initial: const Locale('en'),
    );
    addTearDown(cubit.close);

    expect(cubit.state, const Locale('en'));
  });
}
