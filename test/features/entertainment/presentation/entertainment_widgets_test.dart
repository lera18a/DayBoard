import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/domain/zodiac_sign.dart';
import 'package:day_board/features/entertainment/domain/entertainment_snapshot.dart';
import 'package:day_board/features/entertainment/domain/horoscope.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/entertainment_test_app.dart';
import '../../../helpers/fake_entertainment_repositories.dart';
import '../../../helpers/fake_horoscope_source.dart';
import '../../../helpers/fixed_clock.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
  });

  final clock = FixedClock(DateTime.utc(2026, 12, 11, 10));

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> pumpEntertainment(
    WidgetTester tester, {
    FakeHoroscopeSource? source,
    FakeHoroscopeCache? cache,
    FakeEntertainmentRepository? repository,
    Locale locale = const Locale('en'),
  }) async {
    await tester.pumpWidget(
      buildEntertainmentTestApp(
        horoscopeSource: source ?? FakeHoroscopeSource(),
        horoscopeCache: cache ?? FakeHoroscopeCache(),
        repository: repository ?? FakeEntertainmentRepository(),
        clock: clock,
        locale: locale,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows local entertainment and hidden tarot initially', (
    tester,
  ) async {
    await pumpEntertainment(tester);

    expect(find.byKey(const Key('entertainment-tile')), findsOneWidget);
    expect(find.text('Prediction'), findsOneWidget);
    expect(find.byKey(const Key('horoscope-attribution')), findsOneWidget);
    expect(find.text('Powered by FreeHoroscopeAPI'), findsOneWidget);
    expect(find.byKey(const Key('affirmation-section')), findsOneWidget);
    expect(find.byKey(const Key('tarot-card-back-0')), findsOneWidget);
    expect(find.text('Card of the day'), findsNothing);
    expect(find.text('Day\'s number: 4'), findsNothing);
    expect(find.byKey(const Key('dice-roll-button')), findsOneWidget);
  });

  testWidgets('reveals a tarot card after a draw and does not repeat', (
    tester,
  ) async {
    final repository = FakeEntertainmentRepository();
    await pumpEntertainment(tester, repository: repository);

    await tapVisible(tester, find.byKey(const Key('tarot-card-back-0')));

    expect(find.byKey(const Key('tarot-reveal-dialog')), findsOneWidget);
    expect(find.byKey(const Key('tarot-reveal-done')), findsOneWidget);
    expect(find.text('Upright'), findsOneWidget);
    expect(repository.snapshot.tarot, isNotNull);
    await tester.tap(find.byKey(const Key('tarot-reveal-close')));
    await tester.pumpAndSettle();

    expect(find.text('Card of the day'), findsOneWidget);
    expect(find.textContaining('already drawn'), findsOneWidget);
    expect(find.byKey(const Key('tarot-card-back-0')), findsNothing);
    expect(find.byKey(const Key('tarot-revealed-open')), findsOneWidget);
  });

  testWidgets('rolls the dice once and shows the day number', (tester) async {
    final repository = FakeEntertainmentRepository();
    await pumpEntertainment(tester, repository: repository);

    await tapVisible(tester, find.byKey(const Key('dice-roll-button')));

    expect(find.byKey(const Key('dice-day-number')), findsOneWidget);
    expect(find.textContaining('already rolled'), findsOneWidget);
    expect(find.byKey(const Key('dice-roll-button')), findsNothing);
    expect(repository.snapshot.dice, isNotNull);
  });

  testWidgets('animates the dice before revealing the result', (tester) async {
    final repository = FakeEntertainmentRepository();
    await pumpEntertainment(tester, repository: repository);

    final button = find.byKey(const Key('dice-roll-button'));
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pump();

    expect(find.text('Rolling…'), findsOneWidget);
    expect(find.byKey(const Key('dice-day-number')), findsNothing);

    await tester.pump(const Duration(milliseconds: 450));
    expect(find.byKey(const Key('dice-day-number')), findsNothing);

    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dice-day-number')), findsOneWidget);
    expect(repository.snapshot.dice, isNotNull);
  });

  testWidgets('shows the entertainment rules and disclaimer', (tester) async {
    await pumpEntertainment(tester);

    expect(find.textContaining('Entertainment only'), findsOneWidget);

    await tester.tap(find.byKey(const Key('entertainment-rules-button')));
    await tester.pumpAndSettle();

    expect(find.text('Rules'), findsOneWidget);
    expect(find.textContaining('One horoscope'), findsOneWidget);
    expect(find.textContaining('Entertainment only'), findsWidgets);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Rules'), findsNothing);
  });

  testWidgets('shows a translation fallback note', (tester) async {
    final source = FakeHoroscopeSource(
      horoscope: Horoscope(
        sign: ZodiacSign.sagittarius,
        date: DateOnly(2026, 12, 11),
        language: 'ru',
        prediction: 'English prediction',
        fetchedAt: DateTime.utc(2026, 12, 11, 10),
        translationFallback: true,
      ),
    );
    await pumpEntertainment(tester, source: source);

    expect(find.byKey(const Key('horoscope-translation-note')), findsOneWidget);
    expect(find.textContaining('English prediction'), findsOneWidget);
  });

  testWidgets('shows horoscope error and retries without blocking the rest', (
    tester,
  ) async {
    final source = FakeHoroscopeSource()..failure = const NetworkFailure();
    await pumpEntertainment(tester, source: source);

    expect(find.byKey(const Key('horoscope-error')), findsOneWidget);
    expect(find.byKey(const Key('dice-roll-button')), findsOneWidget);
    expect(find.byKey(const Key('tarot-card-back-0')), findsOneWidget);

    source.failure = null;
    await tester.tap(find.byKey(const Key('horoscope-retry')));
    await tester.pumpAndSettle();

    expect(find.text('Prediction'), findsOneWidget);
    expect(find.byKey(const Key('horoscope-error')), findsNothing);
  });

  testWidgets('renders Russian labels', (tester) async {
    await pumpEntertainment(tester, locale: const Locale('ru'));

    expect(find.text('Развлечения'), findsOneWidget);
    expect(find.text('Гороскоп'), findsOneWidget);
    expect(find.text('Установка дня'), findsOneWidget);
    expect(find.text('Таро'), findsOneWidget);
    expect(find.text('Кубик'), findsOneWidget);
  });

  testWidgets('localizes minor arcana names and meanings', (tester) async {
    final repository = FakeEntertainmentRepository(
      snapshot: EntertainmentSnapshot(
        tarot: TarotDraw(
          date: DateOnly(2026, 12, 11),
          cardId: 'minor-wands-ten',
          drawnAt: DateTime.utc(2026, 12, 11, 10),
        ),
      ),
    );
    await pumpEntertainment(
      tester,
      repository: repository,
      locale: const Locale('ru'),
    );

    expect(find.text('Десятка Жезлов'), findsOneWidget);
    expect(find.textContaining('завершение цикла'), findsOneWidget);
  });

  testWidgets('does not overflow at narrow and wide sizes', (tester) async {
    for (final width in <double>[360, 900, 1440]) {
      await tester.binding.setSurfaceSize(Size(width, 900));
      await pumpEntertainment(tester);

      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('entertainment-tile')), findsOneWidget);
    }
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('restores today results after app recreation', (tester) async {
    final repository = FakeEntertainmentRepository();
    final cache = FakeHoroscopeCache();

    await pumpEntertainment(tester, repository: repository, cache: cache);
    await tapVisible(tester, find.byKey(const Key('tarot-card-back-0')));
    await tester.tap(find.byKey(const Key('tarot-reveal-close')));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const Key('dice-roll-button')));

    final diceText = tester
        .widget<Text>(find.byKey(const Key('dice-day-number')))
        .data;

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    await pumpEntertainment(tester, repository: repository, cache: cache);

    expect(find.text('Card of the day'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('dice-day-number'))).data,
      diceText,
    );
    expect(find.byKey(const Key('dice-roll-button')), findsNothing);
    expect(find.byKey(const Key('tarot-card-back-0')), findsNothing);
  });
}
