import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/shared/day_selection/day_selection_cubit.dart';
import 'package:day_board/core/shared/day_selection/local_selected_day_repository.dart';
import 'package:day_board/core/storage/versioned_document.dart';
import 'package:day_board/core/ui/theme/app_colors.dart';
import 'package:day_board/features/habits/data/local_habit_repository.dart';
import 'package:day_board/features/habits/domain/habit.dart';
import 'package:day_board/features/habits/presentation/habits_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_habit_repository.dart';
import '../../../helpers/fake_selected_day_repository.dart';
import '../../../helpers/fixed_clock.dart';
import '../../../helpers/habits_test_app.dart';
import '../../../helpers/in_memory_key_value_store.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
  });

  final clock = FixedClock(DateTime(2026, 12, 11, 10));

  Habit habit({
    String id = 'habit-1',
    String title = 'Читать',
    DateOnly? createdAt,
    Set<DateOnly> completions = const <DateOnly>{},
  }) {
    return Habit(
      id: id,
      title: title,
      createdAt: createdAt ?? DateOnly(2026, 12, 1),
      completions: completions,
    );
  }

  Future<void> pumpHabits(
    WidgetTester tester, {
    FakeHabitRepository? repository,
    FakeSelectedDayRepository? selectedDayRepository,
    Locale locale = const Locale('en'),
  }) async {
    await tester.pumpWidget(
      buildHabitsTestApp(
        repository: repository ?? FakeHabitRepository(),
        selectedDayRepository:
            selectedDayRepository ??
            FakeSelectedDayRepository(storedDate: DateOnly(2026, 12, 5)),
        clock: clock,
        locale: locale,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows an empty state without habits', (tester) async {
    await pumpHabits(tester);

    expect(find.byKey(const Key('habits-empty-state')), findsOneWidget);
    expect(find.text('No habits yet. Add your first one.'), findsOneWidget);
  });

  testWidgets('creates a habit and shows it for the selected day', (
    tester,
  ) async {
    final repository = FakeHabitRepository();
    await pumpHabits(tester, repository: repository);

    await tester.tap(find.byKey(const Key('habits-add-button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('habit-name-field')),
      'Read 20 minutes',
    );
    await tester.tap(find.byKey(const Key('habit-save-button')));
    await tester.pumpAndSettle();

    expect(find.text('Read 20 minutes'), findsOneWidget);
    expect(repository.habits, hasLength(1));
    expect(repository.habits.single.title, 'Read 20 minutes');
  });

  testWidgets('rejects a duplicate habit name', (tester) async {
    final repository = FakeHabitRepository(habits: <Habit>[
      habit(title: 'Read'),
    ]);
    await pumpHabits(tester, repository: repository);

    await tester.tap(find.byKey(const Key('habits-add-button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('habit-name-field')),
      ' read ',
    );
    await tester.tap(find.byKey(const Key('habit-save-button')));
    await tester.pumpAndSettle();

    expect(
      find.text('A habit with this name already exists.'),
      findsOneWidget,
    );
    expect(repository.habits, hasLength(1));
  });

  testWidgets('toggles completion for the selected day', (tester) async {
    final repository = FakeHabitRepository(habits: <Habit>[habit()]);
    await pumpHabits(tester, repository: repository);

    await tester.tap(find.byKey(const Key('habit-checkbox-habit-1')));
    await tester.pumpAndSettle();

    expect(
      repository.habits.single.isCompleted(DateOnly(2026, 12, 5)),
      isTrue,
    );
    var checkbox = tester.widget<Checkbox>(
      find.byKey(const Key('habit-checkbox-habit-1')),
    );
    expect(checkbox.value, isTrue);

    await tester.tap(find.byKey(const Key('habit-checkbox-habit-1')));
    await tester.pumpAndSettle();

    expect(repository.habits.single.completions, isEmpty);
    checkbox = tester.widget<Checkbox>(
      find.byKey(const Key('habit-checkbox-habit-1')),
    );
    expect(checkbox.value, isFalse);
  });

  testWidgets('switching days shows the marks of each day', (tester) async {
    final repository = FakeHabitRepository(habits: <Habit>[habit()]);
    await pumpHabits(tester, repository: repository);

    await tester.tap(find.byKey(const Key('habit-checkbox-habit-1')));
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(HabitsTile));
    final selection = context.read<DaySelectionCubit>();
    await selection.select(DateOnly(2026, 12, 6));
    await tester.pumpAndSettle();

    var checkbox = tester.widget<Checkbox>(
      find.byKey(const Key('habit-checkbox-habit-1')),
    );
    expect(checkbox.value, isFalse);
    expect(find.textContaining('December 6'), findsOneWidget);

    await selection.select(DateOnly(2026, 12, 5));
    await tester.pumpAndSettle();

    checkbox = tester.widget<Checkbox>(
      find.byKey(const Key('habit-checkbox-habit-1')),
    );
    expect(checkbox.value, isTrue);
  });

  testWidgets('disables completion on a future day', (tester) async {
    final repository = FakeHabitRepository(habits: <Habit>[habit()]);
    await pumpHabits(tester, repository: repository);

    final context = tester.element(find.byType(HabitsTile));
    final selection = context.read<DaySelectionCubit>();
    await selection.select(DateOnly(2026, 12, 12));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('habits-future-hint')), findsOneWidget);
    final checkbox = tester.widget<Checkbox>(
      find.byKey(const Key('habit-checkbox-habit-1')),
    );
    expect(checkbox.onChanged, isNull);
  });

  testWidgets('shows streak and 30-day history in the detail sheet', (
    tester,
  ) async {
    final repository = FakeHabitRepository(habits: <Habit>[
      habit(
        createdAt: DateOnly(2026, 12, 10),
        completions: <DateOnly>{
          DateOnly(2026, 12, 3),
          DateOnly(2026, 12, 4),
          DateOnly(2026, 12, 5),
        },
      ),
    ]);
    await pumpHabits(tester, repository: repository);

    await tester.tap(find.text('Читать'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Streak: 3 days'), findsOneWidget);
    expect(find.text('Last 30 days'), findsOneWidget);

    final historyCells = find.byWidgetPredicate((widget) {
      final key = widget.key;
      return key is ValueKey<String> &&
          key.value.startsWith('habit-history-');
    });
    expect(historyCells, findsNWidgets(30));

    final completed = tester.widget<Container>(
      find.byKey(const Key('habit-history-2026-12-03')),
    );
    final decoration = completed.decoration! as BoxDecoration;
    expect(decoration.color, AppColors.primary);
  });

  testWidgets('renames a habit and keeps its history', (tester) async {
    final repository = FakeHabitRepository(habits: <Habit>[
      habit(completions: <DateOnly>{DateOnly(2026, 12, 5)}),
    ]);
    await pumpHabits(tester, repository: repository);

    await tester.tap(find.byKey(const Key('habit-menu-habit-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rename'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('habit-name-field')),
      'Read 30 minutes',
    );
    await tester.tap(find.byKey(const Key('habit-save-button')));
    await tester.pumpAndSettle();

    expect(find.text('Read 30 minutes'), findsOneWidget);
    expect(repository.habits.single.title, 'Read 30 minutes');
    expect(
      repository.habits.single.isCompleted(DateOnly(2026, 12, 5)),
      isTrue,
    );
  });

  testWidgets('deletes a habit after confirmation', (tester) async {
    final repository = FakeHabitRepository(habits: <Habit>[habit()]);
    await pumpHabits(tester, repository: repository);

    await tester.tap(find.byKey(const Key('habit-menu-habit-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete habit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('habit-row-habit-1')), findsNothing);
    expect(repository.habits, isEmpty);
  });

  testWidgets('renders Russian habit labels', (tester) async {
    await pumpHabits(
      tester,
      repository: FakeHabitRepository(habits: <Habit>[habit()]),
      locale: const Locale('ru'),
    );

    expect(find.text('Привычки'), findsOneWidget);
    expect(find.text('Добавить привычку'), findsOneWidget);
    expect(find.text('0 дней'), findsOneWidget);
  });

  testWidgets('does not overflow at narrow and wide sizes', (tester) async {
    for (final width in <double>[360, 900, 1440]) {
      await tester.binding.setSurfaceSize(Size(width, 900));
      await pumpHabits(
        tester,
        repository: FakeHabitRepository(habits: <Habit>[habit()]),
      );

      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('habits-tile')), findsOneWidget);
    }
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('restores a habit and its marks after app recreation', (
    tester,
  ) async {
    final store = InMemoryKeyValueStore();
    final habitRepository = LocalHabitRepository(
      VersionedDocumentStore(store),
    );
    final selectedRepository = LocalSelectedDayRepository(
      VersionedDocumentStore(store),
    );

    await tester.pumpWidget(
      buildHabitsTestApp(
        repository: habitRepository,
        selectedDayRepository: selectedRepository,
        clock: clock,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('habits-add-button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('habit-name-field')),
      'Persisted habit',
    );
    await tester.tap(find.byKey(const Key('habit-save-button')));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      buildHabitsTestApp(
        repository: LocalHabitRepository(VersionedDocumentStore(store)),
        selectedDayRepository: LocalSelectedDayRepository(
          VersionedDocumentStore(store),
        ),
        clock: clock,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Persisted habit'), findsOneWidget);
    final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
    expect(checkbox.value, isTrue);
  });
}
