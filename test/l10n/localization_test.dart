import 'package:day_board/l10n/app_localizations.dart';
import 'package:day_board/l10n/l10n.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<BuildContext> pumpLocale(WidgetTester tester, Locale locale) async {
    late BuildContext captured;
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            captured = context;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    return captured;
  }

  test('supports Russian and English', () {
    final languages = AppLocalizations.supportedLocales
        .map((locale) => locale.languageCode)
        .toSet();

    expect(languages, containsAll(<String>['ru', 'en']));
  });

  testWidgets('resolves Russian strings', (tester) async {
    final context = await pumpLocale(tester, const Locale('ru'));

    expect(context.l10n.actionSave, 'Сохранить');
    expect(context.l10n.failureNetwork, contains('Нет соединения'));
  });

  testWidgets('resolves English strings', (tester) async {
    final context = await pumpLocale(tester, const Locale('en'));

    expect(context.l10n.actionSave, 'Save');
    expect(context.l10n.failureNetwork, contains('No connection'));
  });

  testWidgets('formats plural and placeholder messages', (tester) async {
    final ru = await pumpLocale(tester, const Locale('ru'));

    expect(ru.l10n.failureQuota(1), contains('1 секунду'));
    expect(ru.l10n.failureQuota(5), contains('5 секунд'));
    expect(ru.l10n.failureServer(500), contains('500'));

    final en = await pumpLocale(tester, const Locale('en'));

    expect(en.l10n.failureQuota(1), contains('1 second'));
    expect(en.l10n.failureQuota(5), contains('5 seconds'));
  });
}
