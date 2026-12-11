import 'package:day_board/core/domain/app_failure.dart';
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

  testWidgets('localizes every failure type in Russian', (tester) async {
    final context = await pumpLocale(tester, const Locale('ru'));
    final l10n = context.l10n;

    expect(const NetworkFailure().localizedMessage(l10n), contains('сеть'));
    expect(const TimeoutFailure().localizedMessage(l10n), contains('долго'));
    expect(const UnauthorizedFailure().localizedMessage(l10n), contains('ключ'));
    expect(
      const PaymentRequiredFailure().localizedMessage(l10n),
      contains('балансе'),
    );
    expect(
      const QuotaFailure(retryAfterSeconds: 5).localizedMessage(l10n),
      contains('5 секунд'),
    );
    expect(
      const ServerFailure(statusCode: 503).localizedMessage(l10n),
      contains('503'),
    );
    expect(
      const InvalidInputFailure().localizedMessage(l10n),
      contains('некорректные'),
    );
    expect(const StorageFailure().localizedMessage(l10n), contains('данные'));
    expect(const NotFoundFailure().localizedMessage(l10n), contains('не найдены'));
    expect(
      const UnavailableFailure().localizedMessage(l10n),
      contains('недоступен'),
    );
    expect(const UnknownFailure().localizedMessage(l10n), contains('не так'));
  });

  testWidgets('localizes failures in English', (tester) async {
    final context = await pumpLocale(tester, const Locale('en'));
    final l10n = context.l10n;

    expect(const NetworkFailure().localizedMessage(l10n), contains('network'));
    expect(
      const QuotaFailure(retryAfterSeconds: 1).localizedMessage(l10n),
      contains('1 second'),
    );
    expect(
      const ServerFailure(statusCode: 500).localizedMessage(l10n),
      contains('500'),
    );
  });
}
