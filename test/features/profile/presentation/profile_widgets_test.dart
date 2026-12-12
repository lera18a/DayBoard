import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/storage/versioned_document.dart';
import 'package:day_board/features/profile/data/local_profile_repository.dart';
import 'package:day_board/core/domain/interest.dart';
import 'package:day_board/features/news/presentation/news_bloc.dart';
import 'package:day_board/features/profile/domain/user_profile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_profile_repository.dart';
import '../../../helpers/fixed_clock.dart';
import '../../../helpers/in_memory_key_value_store.dart';
import '../../../helpers/profile_test_app.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
  });

  final clock = FixedClock(DateTime(2026, 12, 11, 10));

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('blocks the dashboard until onboarding is complete', (
    tester,
  ) async {
    final repository = FakeProfileRepository();

    await tester.pumpWidget(
      buildProfileTestApp(repository: repository, clock: clock),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('profile-onboarding')), findsOneWidget);
    expect(find.byKey(const Key('dashboard-page')), findsNothing);
  });

  testWidgets('does not preselect interests during onboarding', (tester) async {
    final repository = FakeProfileRepository();

    await tester.pumpWidget(
      buildProfileTestApp(repository: repository, clock: clock),
    );
    await tester.pumpAndSettle();

    final chips = tester.widgetList<FilterChip>(find.byType(FilterChip));
    expect(chips, isNotEmpty);
    expect(chips.every((chip) => chip.selected == false), isTrue);
  });

  testWidgets('validates a missing birth date on onboarding', (tester) async {
    final repository = FakeProfileRepository();

    await tester.pumpWidget(
      buildProfileTestApp(repository: repository, clock: clock),
    );
    await tester.pumpAndSettle();

    await tapVisible(
      tester,
      find.byKey(const Key('onboarding-start-button')),
    );

    expect(find.text('Enter your date of birth.'), findsOneWidget);
    expect(find.byKey(const Key('dashboard-page')), findsNothing);
    expect(repository.saveCalls, 0);
  });

  testWidgets('completes onboarding without preselected interests', (
    tester,
  ) async {
    final repository = FakeProfileRepository();

    await tester.pumpWidget(
      buildProfileTestApp(repository: repository, clock: clock),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('onboarding-name-field')),
      'Anna',
    );
    await tester.tap(find.byKey(const Key('onboarding-date-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tapVisible(
      tester,
      find.byKey(const Key('onboarding-start-button')),
    );

    expect(find.byKey(const Key('dashboard-page')), findsOneWidget);
    expect(find.byKey(const Key('profile-identity-tile')), findsOneWidget);
    expect(
      find.byKey(const Key('profile-interests-section')),
      findsOneWidget,
    );
    expect(find.text('Hi, Anna!'), findsOneWidget);
    expect(
      find.text(
        'No interests selected yet. News is ranked by your marks and freshness.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('interest-chip-technology')), findsNothing);
    expect(repository.storedProfile?.interests, isEmpty);
    expect(repository.storedProfile?.name, 'Anna');
  });

  testWidgets('switches between English and Russian from the header', (
    tester,
  ) async {
    final repository = FakeProfileRepository(
      storedProfile: UserProfile(
        name: 'Anna',
        birthDate: DateOnly(1996, 12, 11),
        interests: <Interest>{Interest.technology},
      ),
    );

    await tester.pumpWidget(
      buildProfileTestApp(repository: repository, clock: clock),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hi, Anna!'), findsOneWidget);

    await tester.tap(find.byKey(const Key('language-toggle-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Russian'));
    await tester.pumpAndSettle();

    expect(find.text('Привет, Anna!'), findsOneWidget);
    expect(find.text('Календарь'), findsOneWidget);

    final dashboardContext = tester.element(
      find.byKey(const Key('dashboard-page')),
    );
    expect(dashboardContext.read<NewsBloc>().locale, 'ru');
  });

  testWidgets('toggles between the light and dark themes', (tester) async {
    final repository = FakeProfileRepository(
      storedProfile: UserProfile(
        name: 'Anna',
        birthDate: DateOnly(1996, 12, 11),
        interests: <Interest>{Interest.technology},
      ),
    );

    await tester.pumpWidget(
      buildProfileTestApp(repository: repository, clock: clock),
    );
    await tester.pumpAndSettle();

    final dashboard = find.byKey(const Key('dashboard-page'));
    expect(Theme.of(tester.element(dashboard)).brightness, Brightness.light);

    await tester.tap(find.byKey(const Key('theme-toggle-button')));
    await tester.pumpAndSettle();

    expect(Theme.of(tester.element(dashboard)).brightness, Brightness.dark);
    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
  });

  testWidgets('auto-saves a changed name and updates the greeting', (
    tester,
  ) async {
    final repository = FakeProfileRepository(
      storedProfile: UserProfile(
        name: 'Anna',
        birthDate: DateOnly(1996, 12, 11),
        interests: <Interest>{Interest.technology},
      ),
    );

    await tester.pumpWidget(
      buildProfileTestApp(repository: repository, clock: clock),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profile-edit-button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('profile-name-field')),
      'Maria',
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(repository.storedProfile?.name, 'Maria');

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(find.text('Hi, Maria!'), findsOneWidget);
  });

  testWidgets('auto-saves interest changes', (tester) async {
    final repository = FakeProfileRepository(
      storedProfile: UserProfile(
        name: 'Anna',
        birthDate: DateOnly(1996, 12, 11),
        interests: <Interest>{Interest.technology, Interest.science},
      ),
    );

    await tester.pumpWidget(
      buildProfileTestApp(repository: repository, clock: clock),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profile-interests-edit-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('edit-interest-technology')));
    await tester.pumpAndSettle();

    expect(repository.storedProfile?.interests, isNot(contains(Interest.technology)));

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('interest-chip-technology')),
      findsNothing,
    );

    final dashboardContext = tester.element(
      find.byKey(const Key('dashboard-page')),
    );
    expect(
      dashboardContext.read<NewsBloc>().interests,
      isNot(contains(Interest.technology)),
    );
  });

  testWidgets('confirms profile reset and returns to onboarding', (
    tester,
  ) async {
    final repository = FakeProfileRepository(
      storedProfile: UserProfile(
        name: 'Anna',
        birthDate: DateOnly(1996, 12, 11),
        interests: <Interest>{Interest.technology},
      ),
    );

    await tester.pumpWidget(
      buildProfileTestApp(repository: repository, clock: clock),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profile-menu-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('profile-onboarding')), findsOneWidget);
    expect(repository.storedProfile, isNull);
    expect(repository.clearCalls, 1);
  });

  testWidgets('renders Russian labels and age', (tester) async {
    final repository = FakeProfileRepository(
      storedProfile: UserProfile(
        name: 'Анна',
        birthDate: DateOnly(1996, 12, 11),
        interests: <Interest>{Interest.technology},
      ),
    );

    await tester.pumpWidget(
      buildProfileTestApp(
        repository: repository,
        clock: clock,
        locale: const Locale('ru'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Привет, Анна!'), findsOneWidget);
    expect(find.text('30 лет'), findsOneWidget);
    expect(find.text('Технологии'), findsOneWidget);
  });

  testWidgets('shows an empty interests state', (tester) async {
    final repository = FakeProfileRepository(
      storedProfile: UserProfile(
        name: 'Anna',
        birthDate: DateOnly(1996, 12, 11),
        interests: const <Interest>{},
      ),
    );

    await tester.pumpWidget(
      buildProfileTestApp(repository: repository, clock: clock),
    );
    await tester.pumpAndSettle();

    expect(find.text('No interests selected yet. News is ranked by your marks and freshness.'), findsOneWidget);
  });

  testWidgets('restores a profile from storage after app recreation', (
    tester,
  ) async {
    final store = InMemoryKeyValueStore();
    final firstRepository = LocalProfileRepository(
      VersionedDocumentStore(store),
    );
    final profile = UserProfile(
      name: 'Anna',
      birthDate: DateOnly(1996, 12, 11),
      interests: <Interest>{Interest.technology},
    );

    await tester.pumpWidget(
      buildProfileTestApp(repository: firstRepository, clock: clock),
    );
    await tester.pumpAndSettle();
    await firstRepository.save(profile);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    final secondRepository = LocalProfileRepository(
      VersionedDocumentStore(store),
    );
    await tester.pumpWidget(
      buildProfileTestApp(repository: secondRepository, clock: clock),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('dashboard-page')), findsOneWidget);
    expect(find.text('Hi, Anna!'), findsOneWidget);
  });
}
