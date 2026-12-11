import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/shared/day_selection/day_selection_cubit.dart';
import 'package:day_board/core/utils/id_generator.dart';
import 'package:day_board/features/habits/domain/habit.dart';
import 'package:day_board/features/habits/domain/habit_validation.dart';
import 'package:day_board/features/habits/presentation/habits_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_habit_repository.dart';
import '../../../helpers/fake_selected_day_repository.dart';
import '../../../helpers/fixed_clock.dart';

void main() {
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

  Future<(HabitsBloc, FakeHabitRepository, DaySelectionCubit)> createBloc({
    List<Habit> habits = const <Habit>[],
    DateOnly? selectedDate,
  }) async {
    final repository = FakeHabitRepository(habits: habits);
    final selection = DaySelectionCubit(
      repository: FakeSelectedDayRepository(storedDate: selectedDate),
      clock: clock,
    );
    await selection.load();
    final bloc = HabitsBloc(
      repository: repository,
      idGenerator: TimestampIdGenerator(clock: clock),
      daySelectionCubit: selection,
      clock: clock,
    );
    return (bloc, repository, selection);
  }

  Future<HabitsReady> startAndWait(HabitsBloc bloc) async {
    bloc.add(const HabitsStarted());
    final state = await bloc.stream.firstWhere(
      (state) => state is HabitsReady,
    );
    return state as HabitsReady;
  }

  Future<HabitsReady> waitFor(
    HabitsBloc bloc,
    bool Function(HabitsReady state) predicate,
  ) async {
    final state = await bloc.stream.firstWhere(
      (state) => state is HabitsReady && predicate(state),
    );
    return state as HabitsReady;
  }

  test('loads habits for the selected date', () async {
    final (bloc, _, _) = await createBloc(
      habits: <Habit>[habit()],
      selectedDate: DateOnly(2026, 12, 5),
    );

    final state = await startAndWait(bloc);

    expect(state.habits, hasLength(1));
    expect(state.selectedDate, DateOnly(2026, 12, 5));
  });

  test('reports a load failure', () async {
    final (bloc, repository, _) = await createBloc();
    repository.readFailure = const StorageFailure();

    bloc.add(const HabitsStarted());

    final state = await bloc.stream.firstWhere(
      (state) => state is HabitsLoadFailure,
    );
    expect((state as HabitsLoadFailure).failure, isA<StorageFailure>());
  });

  test('follows the shared selected day', () async {
    final (bloc, _, selection) = await createBloc(
      habits: <Habit>[habit()],
      selectedDate: DateOnly(2026, 12, 5),
    );
    await startAndWait(bloc);

    await selection.select(DateOnly(2026, 12, 6));

    final state = await waitFor(
      bloc,
      (state) => state.selectedDate == DateOnly(2026, 12, 6),
    );
    expect(state.selectedDate, DateOnly(2026, 12, 6));
  });

  test('creates a habit with a trimmed title and today as creation date', () async {
    final (bloc, repository, _) = await createBloc();
    await startAndWait(bloc);

    bloc.add(const HabitCreated('  Читать  '));

    final state = await waitFor(
      bloc,
      (state) => state.habits.isNotEmpty && !state.isSaving,
    );
    expect(state.habits.single.title, 'Читать');
    expect(state.habits.single.createdAt, DateOnly(2026, 12, 11));
    expect(repository.habits, hasLength(1));
    expect(repository.saveCalls, 1);
  });

  test('rejects empty, too long and duplicate names', () async {
    final (bloc, repository, _) = await createBloc(
      habits: <Habit>[habit(title: 'Читать')],
    );
    await startAndWait(bloc);

    bloc.add(const HabitCreated('  '));
    var state = await waitFor(
      bloc,
      (state) => state.validationError == HabitValidationError.required,
    );
    expect(repository.saveCalls, 0);

    bloc.add(HabitCreated('a' * 61));
    state = await waitFor(
      bloc,
      (state) => state.validationError == HabitValidationError.tooLong,
    );
    expect(state.habits, hasLength(1));

    bloc.add(const HabitCreated(' читать '));
    state = await waitFor(
      bloc,
      (state) => state.validationError == HabitValidationError.duplicate,
    );
    expect(repository.saveCalls, 0);
  });

  test('renames a habit and keeps its completions', () async {
    final completed = habit(
      completions: <DateOnly>{DateOnly(2026, 12, 5)},
    );
    final (bloc, repository, _) = await createBloc(habits: <Habit>[completed]);
    await startAndWait(bloc);

    bloc.add(
      const HabitRenamed(id: 'habit-1', title: '  Читать 30 минут '),
    );

    final state = await waitFor(
      bloc,
      (state) => state.habits.single.title == 'Читать 30 минут' && !state.isSaving,
    );
    expect(state.habits.single.completions, completed.completions);
    expect(repository.habits.single.title, 'Читать 30 минут');
  });

  test('rejects a duplicate rename but allows the same title', () async {
    final (bloc, repository, _) = await createBloc(
      habits: <Habit>[
        habit(id: '1', title: 'Читать'),
        habit(id: '2', title: 'Зарядка'),
      ],
    );
    await startAndWait(bloc);

    bloc.add(const HabitRenamed(id: '2', title: 'читать'));
    final state = await waitFor(
      bloc,
      (state) => state.validationError == HabitValidationError.duplicate,
    );
    expect(state.habits.last.title, 'Зарядка');

    bloc.add(const HabitRenamed(id: '1', title: 'Читать'));
    await waitFor(
      bloc,
      (state) => state.validationError == null && !state.isSaving,
    );
    expect(repository.habits.first.title, 'Читать');
  });

  test('toggles any past date and persists it', () async {
    final (bloc, repository, _) = await createBloc(
      habits: <Habit>[habit()],
      selectedDate: DateOnly(2026, 12, 3),
    );
    await startAndWait(bloc);

    bloc.add(
      HabitToggled(id: 'habit-1', date: DateOnly(2026, 12, 3)),
    );

    final state = await waitFor(
      bloc,
      (state) =>
          state.habits.single.isCompleted(DateOnly(2026, 12, 3)) &&
          !state.isSaving,
    );
    expect(state.habits.single.isCompleted(DateOnly(2026, 12, 3)), isTrue);
    expect(repository.habits.single.completions, hasLength(1));

    bloc.add(
      HabitToggled(id: 'habit-1', date: DateOnly(2026, 12, 3)),
    );
    final cleared = await waitFor(
      bloc,
      (state) =>
          !state.habits.single.isCompleted(DateOnly(2026, 12, 3)) &&
          !state.isSaving,
    );
    expect(cleared.habits.single.completions, isEmpty);
  });

  test('ignores a toggle on a future date', () async {
    final (bloc, repository, _) = await createBloc(
      habits: <Habit>[habit()],
    );
    await startAndWait(bloc);

    bloc.add(
      HabitToggled(id: 'habit-1', date: DateOnly(2026, 12, 12)),
    );
    await Future<void>.delayed(Duration.zero);

    expect(repository.saveCalls, 0);
    final state = bloc.state as HabitsReady;
    expect(state.habits.single.completions, isEmpty);
  });

  test('deletes a habit and its history', () async {
    final (bloc, repository, _) = await createBloc(
      habits: <Habit>[
        habit(completions: <DateOnly>{DateOnly(2026, 12, 5)}),
      ],
    );
    await startAndWait(bloc);

    bloc.add(const HabitDeleted('habit-1'));

    final state = await waitFor(bloc, (state) => state.habits.isEmpty && !state.isSaving);
    expect(state.habits, isEmpty);
    expect(repository.habits, isEmpty);
  });

  test('exposes a save failure and keeps optimistic data', () async {
    final (bloc, repository, _) = await createBloc();
    await startAndWait(bloc);
    repository.saveFailure = const StorageFailure();

    bloc.add(const HabitCreated('Читать'));

    final state = await waitFor(
      bloc,
      (state) => state.saveFailure is StorageFailure,
    );
    expect(state.habits, hasLength(1));
    expect(state.isSaving, isFalse);
  });

  test('reloads persisted habits into a new bloc', () async {
    final (bloc, repository, selection) = await createBloc();
    await startAndWait(bloc);
    bloc.add(const HabitCreated('Читать'));
    await waitFor(bloc, (state) => state.habits.isNotEmpty && !state.isSaving);

    final secondBloc = HabitsBloc(
      repository: repository,
      idGenerator: TimestampIdGenerator(clock: clock),
      daySelectionCubit: selection,
      clock: clock,
    );
    final state = await startAndWait(secondBloc);

    expect(state.habits, hasLength(1));
    expect(state.habits.single.title, 'Читать');
  });
}
