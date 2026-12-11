import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/shared/day_selection/local_selected_day_repository.dart';
import 'package:day_board/core/storage/versioned_document.dart';
import 'package:day_board/features/calendar/data/local_calendar_repository.dart';
import 'package:day_board/features/calendar/domain/calendar_event.dart';
import 'package:day_board/features/calendar/domain/event_color.dart';
import 'package:day_board/features/calendar/presentation/calendar_day_cell.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/calendar_test_app.dart';
import '../../../helpers/fake_calendar_repository.dart';
import '../../../helpers/fake_selected_day_repository.dart';
import '../../../helpers/fixed_clock.dart';
import '../../../helpers/in_memory_key_value_store.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
  });

  final clock = FixedClock(DateTime(2026, 12, 11, 10, 10));

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  CalendarEvent event({
    required String id,
    required String title,
    DateOnly? date,
    int? startMinutes,
    int? endMinutes,
    EventColor color = EventColor.purple,
  }) {
    return CalendarEvent(
      id: id,
      title: title,
      date: date ?? DateOnly(2026, 12, 5),
      color: color,
      startMinutes: startMinutes,
      endMinutes: endMinutes,
    );
  }

  Future<void> pumpCalendar(
    WidgetTester tester, {
    FakeCalendarRepository? repository,
    FakeSelectedDayRepository? selectedDayRepository,
    Locale locale = const Locale('en'),
  }) async {
    await tester.pumpWidget(
      buildCalendarTestApp(
        repository: repository ?? FakeCalendarRepository(),
        selectedDayRepository:
            selectedDayRepository ?? FakeSelectedDayRepository(),
        clock: clock,
        locale: locale,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders a Monday-first six-week grid and event marker', (
    tester,
  ) async {
    final repository = FakeCalendarRepository(
      events: <CalendarEvent>[
        event(id: 'event-1', title: 'Встреча'),
      ],
    );
    await pumpCalendar(
      tester,
      repository: repository,
      selectedDayRepository: FakeSelectedDayRepository(
        storedDate: DateOnly(2026, 12, 5),
      ),
    );

    expect(find.byType(CalendarDayCell), findsNWidgets(42));
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('Mon'), findsOneWidget);
    expect(find.byKey(const Key('calendar-day-2026-12-05')), findsOneWidget);
    expect(
      find.byKey(const Key('calendar-event-dot-2026-12-05')),
      findsOneWidget,
    );
  });

  testWidgets('selecting a day updates the shared date and events tile', (
    tester,
  ) async {
    final selectedDay = FakeSelectedDayRepository(
      storedDate: DateOnly(2026, 12, 5),
    );
    await pumpCalendar(tester, selectedDayRepository: selectedDay);

    await tester.tap(find.byKey(const Key('calendar-day-2026-12-20')));
    await tester.pumpAndSettle();

    final dayTitle = tester.widget<Text>(
      find.byKey(const Key('events-day-title')),
    );
    expect(dayTitle.data, contains('December 20'));
    expect(selectedDay.storedDate, DateOnly(2026, 12, 20));
  });

  testWidgets('month navigation selects the first day and today returns', (
    tester,
  ) async {
    final selectedDay = FakeSelectedDayRepository(
      storedDate: DateOnly(2026, 12, 5),
    );
    await pumpCalendar(tester, selectedDayRepository: selectedDay);

    await tester.tap(find.byKey(const Key('calendar-next-month')));
    await tester.pumpAndSettle();

    expect(find.text('January 2027'), findsOneWidget);
    expect(find.textContaining('January 1'), findsOneWidget);
    expect(selectedDay.storedDate, DateOnly(2027, 1, 1));

    await tester.tap(find.byKey(const Key('calendar-today')));
    await tester.pumpAndSettle();

    expect(find.text('December 2026'), findsOneWidget);
    expect(selectedDay.storedDate, DateOnly(2026, 12, 11));
  });

  testWidgets('orders all-day and timed events in the day tile', (
    tester,
  ) async {
    final repository = FakeCalendarRepository(
      events: <CalendarEvent>[
        event(
          id: 'afternoon',
          title: 'Созвон',
          startMinutes: 900,
          color: EventColor.blue,
        ),
        event(
          id: 'morning',
          title: 'Встреча',
          startMinutes: 540,
          color: EventColor.purple,
        ),
        event(
          id: 'all-day',
          title: 'День рождения',
          color: EventColor.pink,
        ),
      ],
    );
    await pumpCalendar(
      tester,
      repository: repository,
      selectedDayRepository: FakeSelectedDayRepository(
        storedDate: DateOnly(2026, 12, 5),
      ),
    );

    final allDay = tester.getTopLeft(
      find.byKey(const Key('event-item-all-day')),
    );
    final morning = tester.getTopLeft(
      find.byKey(const Key('event-item-morning')),
    );
    final afternoon = tester.getTopLeft(
      find.byKey(const Key('event-item-afternoon')),
    );

    expect(allDay.dy, lessThan(morning.dy));
    expect(morning.dy, lessThan(afternoon.dy));
    expect(find.text('All day'), findsOneWidget);
  });

  testWidgets('shows an empty state for a day without events', (tester) async {
    await pumpCalendar(tester);

    expect(find.byKey(const Key('events-empty-state')), findsOneWidget);
    expect(find.text('No events for this day'), findsOneWidget);
  });

  testWidgets('creates an event from the form and shows it on the day', (
    tester,
  ) async {
    final repository = FakeCalendarRepository();
    await pumpCalendar(
      tester,
      repository: repository,
      selectedDayRepository: FakeSelectedDayRepository(
        storedDate: DateOnly(2026, 12, 5),
      ),
    );

    await tapVisible(tester, find.byKey(const Key('events-add-button')));
    await tester.enterText(
      find.byKey(const Key('event-title-field')),
      'Team sync',
    );
    await tapVisible(tester, find.byKey(const Key('event-save-button')));

    expect(find.text('Team sync'), findsOneWidget);
    expect(repository.events, hasLength(1));
    expect(repository.events.single.date, DateOnly(2026, 12, 5));
    expect(repository.events.single.startMinutes, 660);
  });

  testWidgets('requires an event title', (tester) async {
    final repository = FakeCalendarRepository();
    await pumpCalendar(tester, repository: repository);

    await tapVisible(tester, find.byKey(const Key('events-add-button')));
    await tapVisible(tester, find.byKey(const Key('event-save-button')));

    expect(find.text('Enter an event title.'), findsOneWidget);
    expect(find.byKey(const Key('event-save-button')), findsOneWidget);
    expect(repository.events, isEmpty);
  });

  testWidgets('all-day switch hides the time fields', (tester) async {
    await pumpCalendar(tester);

    await tapVisible(tester, find.byKey(const Key('events-add-button')));

    expect(find.byKey(const Key('event-start-field')), findsOneWidget);
    expect(find.byKey(const Key('event-end-field')), findsOneWidget);

    await tapVisible(tester, find.byKey(const Key('event-all-day-switch')));

    expect(find.byKey(const Key('event-start-field')), findsNothing);
    expect(find.byKey(const Key('event-end-field')), findsNothing);
  });

  testWidgets('deletes an event after confirmation', (tester) async {
    final repository = FakeCalendarRepository(
      events: <CalendarEvent>[
        event(id: 'event-1', title: 'Встреча'),
      ],
    );
    await pumpCalendar(
      tester,
      repository: repository,
      selectedDayRepository: FakeSelectedDayRepository(
        storedDate: DateOnly(2026, 12, 5),
      ),
    );

    await tapVisible(tester, find.byKey(const Key('event-item-event-1')));
    await tapVisible(tester, find.byKey(const Key('event-delete-button')));
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('event-item-event-1')), findsNothing);
    expect(repository.events, isEmpty);
  });

  testWidgets('renders Russian calendar labels', (tester) async {
    await pumpCalendar(tester, locale: const Locale('ru'));

    expect(find.text('Календарь'), findsOneWidget);
    expect(find.text('События дня'), findsOneWidget);
    expect(find.textContaining('Декабрь'), findsOneWidget);
    expect(find.text('Пн'), findsOneWidget);
  });

  testWidgets('does not overflow at narrow and wide sizes', (tester) async {
    for (final width in <double>[360, 900, 1440]) {
      await tester.binding.setSurfaceSize(Size(width, 900));
      await pumpCalendar(tester);

      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('calendar-tile')), findsOneWidget);
    }
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('restores events and the selected day after app recreation', (
    tester,
  ) async {
    final store = InMemoryKeyValueStore();
    final calendarRepository = LocalCalendarRepository(
      VersionedDocumentStore(store),
    );
    final selectedRepository = LocalSelectedDayRepository(
      VersionedDocumentStore(store),
    );

    await tester.pumpWidget(
      buildCalendarTestApp(
        repository: calendarRepository,
        selectedDayRepository: selectedRepository,
        clock: clock,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('calendar-day-2026-12-20')));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const Key('events-add-button')));
    await tester.enterText(
      find.byKey(const Key('event-title-field')),
      'Persisted event',
    );
    await tapVisible(tester, find.byKey(const Key('event-save-button')));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      buildCalendarTestApp(
        repository: LocalCalendarRepository(
          VersionedDocumentStore(store),
        ),
        selectedDayRepository: LocalSelectedDayRepository(
          VersionedDocumentStore(store),
        ),
        clock: clock,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Persisted event'), findsOneWidget);
    final dayTitle = tester.widget<Text>(
      find.byKey(const Key('events-day-title')),
    );
    expect(dayTitle.data, contains('December 20'));
  });
}
