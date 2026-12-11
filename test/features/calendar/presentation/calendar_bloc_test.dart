import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/shared/day_selection/day_selection_cubit.dart';
import 'package:day_board/core/utils/id_generator.dart';
import 'package:day_board/features/calendar/domain/calendar_event.dart';
import 'package:day_board/features/calendar/domain/calendar_month.dart';
import 'package:day_board/features/calendar/domain/event_color.dart';
import 'package:day_board/features/calendar/presentation/calendar_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_calendar_repository.dart';
import '../../../helpers/fake_selected_day_repository.dart';
import '../../../helpers/fixed_clock.dart';

void main() {
  final clock = FixedClock(DateTime(2026, 12, 11, 10));

  CalendarEvent event({
    String id = 'event-1',
    String title = 'Встреча',
    DateOnly? date,
    int? start = 600,
    int? end = 660,
    EventColor color = EventColor.purple,
  }) {
    return CalendarEvent(
      id: id,
      title: title,
      date: date ?? DateOnly(2026, 12, 5),
      color: color,
      startMinutes: start,
      endMinutes: end,
    );
  }

  Future<(CalendarBloc, FakeCalendarRepository, DaySelectionCubit)> createBloc({
    List<CalendarEvent> events = const <CalendarEvent>[],
    DateOnly? selectedDate,
  }) async {
    final calendarRepository = FakeCalendarRepository(events: events);
    final selectedRepository = FakeSelectedDayRepository(
      storedDate: selectedDate,
    );
    final selection = DaySelectionCubit(
      repository: selectedRepository,
      clock: clock,
    );
    await selection.load();
    final bloc = CalendarBloc(
      repository: calendarRepository,
      idGenerator: TimestampIdGenerator(clock: clock),
      daySelectionCubit: selection,
      clock: clock,
    );
    return (bloc, calendarRepository, selection);
  }

  Future<CalendarReady> startAndWait(CalendarBloc bloc) async {
    bloc.add(const CalendarStarted());
    final state = await bloc.stream.firstWhere(
      (state) => state is CalendarReady,
    );
    return state as CalendarReady;
  }

  Future<CalendarReady> waitFor(
    CalendarBloc bloc,
    bool Function(CalendarReady state) predicate,
  ) async {
    final state = await bloc.stream.firstWhere(
      (state) => state is CalendarReady && predicate(state),
    );
    return state as CalendarReady;
  }

  test('loads events and the selected date', () async {
    final (bloc, _, _) = await createBloc(
      events: <CalendarEvent>[
        event(id: '1', date: DateOnly(2026, 12, 5)),
        event(id: '2', date: DateOnly(2026, 12, 5)),
      ],
      selectedDate: DateOnly(2026, 12, 5),
    );

    final state = await startAndWait(bloc);

    expect(state.events, hasLength(2));
    expect(state.selectedDate, DateOnly(2026, 12, 5));
    expect(state.visibleMonth, CalendarMonth(2026, 12));
  });

  test('reports a load failure', () async {
    final (bloc, repository, _) = await createBloc();
    repository.readFailure = const StorageFailure();

    bloc.add(const CalendarStarted());

    final state = await bloc.stream.firstWhere(
      (state) => state is CalendarLoadFailure,
    );
    expect((state as CalendarLoadFailure).failure, isA<StorageFailure>());
  });

  test('month change selects the first day and persists it', () async {
    final (bloc, _, selection) = await createBloc(
      selectedDate: DateOnly(2026, 12, 5),
    );
    await startAndWait(bloc);

    bloc.add(const CalendarMonthChanged(1));

    final state = await waitFor(
      bloc,
      (state) => state.visibleMonth == CalendarMonth(2027, 1),
    );
    expect(state.selectedDate, DateOnly(2027, 1, 1));
    expect(selection.state, DateOnly(2027, 1, 1));
  });

  test('today returns to the current month and date', () async {
    final (bloc, _, selection) = await createBloc(
      selectedDate: DateOnly(2026, 12, 5),
    );
    await startAndWait(bloc);

    bloc.add(const CalendarMonthChanged(1));
    await waitFor(
      bloc,
      (state) => state.visibleMonth == CalendarMonth(2027, 1),
    );

    bloc.add(const CalendarTodaySelected());

    final state = await waitFor(
      bloc,
      (state) => state.selectedDate == DateOnly(2026, 12, 11),
    );
    expect(state.visibleMonth, CalendarMonth(2026, 12));
    expect(selection.state, DateOnly(2026, 12, 11));
  });

  test('selecting a day updates the shared selection', () async {
    final (bloc, _, selection) = await createBloc();
    await startAndWait(bloc);

    bloc.add(CalendarDaySelected(DateOnly(2026, 12, 20)));

    final state = await waitFor(
      bloc,
      (state) => state.selectedDate == DateOnly(2026, 12, 20),
    );
    expect(state.visibleMonth, CalendarMonth(2026, 12));
    expect(selection.state, DateOnly(2026, 12, 20));
  });

  test('external selection updates the calendar', () async {
    final (bloc, _, selection) = await createBloc();
    await startAndWait(bloc);

    await selection.select(DateOnly(2027, 1, 15));

    final state = await waitFor(
      bloc,
      (state) => state.selectedDate == DateOnly(2027, 1, 15),
    );
    expect(state.visibleMonth, CalendarMonth(2027, 1));
  });

  test('creates an event and persists it', () async {
    final (bloc, repository, _) = await createBloc();
    await startAndWait(bloc);

    bloc.add(
      CalendarEventCreated(
        CalendarEventDraft(
          title: ' Новая встреча ',
          date: DateOnly(2026, 12, 5),
          color: EventColor.blue,
          startMinutes: 900,
        ),
      ),
    );

    final state = await waitFor(
      bloc,
      (state) => state.events.isNotEmpty && !state.isSaving,
    );
    expect(state.events.single.title, 'Новая встреча');
    expect(state.events.single.color, EventColor.blue);
    expect(repository.events, hasLength(1));
    expect(repository.saveCalls, 1);
  });

  test('rejects an invalid event draft', () async {
    final (bloc, repository, _) = await createBloc();
    await startAndWait(bloc);

    bloc.add(
      CalendarEventCreated(
        CalendarEventDraft(
          title: ' ',
          date: DateOnly(2026, 12, 5),
          color: EventColor.purple,
          startMinutes: 600,
          endMinutes: 500,
        ),
      ),
    );

    final state = await waitFor(
      bloc,
      (state) => state.saveFailure is InvalidInputFailure,
    );
    expect(state.events, isEmpty);
    expect(repository.saveCalls, 0);
  });

  test('updates and deletes an event', () async {
    final (bloc, repository, _) = await createBloc(
      events: <CalendarEvent>[event()],
    );
    await startAndWait(bloc);

    final updated = event(title: 'Перенесённая встреча', start: 900, end: 960);
    bloc.add(CalendarEventUpdated(updated));

    final afterUpdate = await waitFor(
      bloc,
      (state) => state.events.single.title == 'Перенесённая встреча',
    );
    expect(afterUpdate.events.single.startMinutes, 900);

    bloc.add(const CalendarEventDeleted('event-1'));

    final afterDelete = await waitFor(
      bloc,
      (state) => state.events.isEmpty,
    );
    expect(afterDelete.events, isEmpty);
    expect(repository.events, isEmpty);
  });

  test('exposes a save failure and keeps the optimistic data', () async {
    final (bloc, repository, _) = await createBloc();
    await startAndWait(bloc);
    repository.saveFailure = const StorageFailure();

    bloc.add(
      CalendarEventCreated(
        CalendarEventDraft(
          title: 'Встреча',
          date: DateOnly(2026, 12, 5),
          color: EventColor.purple,
          startMinutes: 600,
        ),
      ),
    );

    final state = await waitFor(
      bloc,
      (state) => state.saveFailure is StorageFailure,
    );
    expect(state.events, hasLength(1));
    expect(state.isSaving, isFalse);
  });

  test('reloads persisted events into a new bloc', () async {
    final (bloc, repository, selection) = await createBloc();
    await startAndWait(bloc);
    bloc.add(
      CalendarEventCreated(
        CalendarEventDraft(
          title: 'Встреча',
          date: DateOnly(2026, 12, 5),
          color: EventColor.purple,
          startMinutes: 600,
        ),
      ),
    );
    await waitFor(bloc, (state) => state.events.isNotEmpty && !state.isSaving);

    final secondBloc = CalendarBloc(
      repository: repository,
      idGenerator: TimestampIdGenerator(clock: clock),
      daySelectionCubit: selection,
      clock: clock,
    );
    final state = await startAndWait(secondBloc);

    expect(state.events, hasLength(1));
    expect(state.selectedDate, DateOnly(2026, 12, 11));
  });
}
