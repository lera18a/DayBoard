import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/domain/interest.dart';
import 'package:day_board/features/calendar/domain/calendar_event.dart';
import 'package:day_board/features/calendar/domain/event_color.dart';
import 'package:day_board/features/habits/domain/habit.dart';
import 'package:day_board/features/profile/domain/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_calendar_repository.dart';
import '../../../helpers/fake_habit_repository.dart';
import '../../../helpers/fake_profile_repository.dart';
import '../../../helpers/fixed_clock.dart';
import '../../../helpers/profile_test_app.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
  });

  final clock = FixedClock(DateTime(2026, 12, 11, 10));
  final repository = FakeProfileRepository(
    storedProfile: UserProfile(
      name: 'Anna',
      birthDate: DateOnly(1996, 12, 11),
      interests: <Interest>{Interest.technology},
    ),
  );

  Future<void> pumpDashboard(WidgetTester tester, Size size) async {
    await tester.binding.setSurfaceSize(size);
    await tester.pumpWidget(
      buildProfileTestApp(repository: repository, clock: clock),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('places the Daybook rail, timeline and horoscope side by side', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpDashboard(tester, const Size(1440, 1800));

    expect(tester.takeException(), isNull);

    final profile = tester.getTopLeft(
      find.byKey(const Key('profile-identity-tile')),
    );
    final calendar = tester.getTopLeft(
      find.byKey(const Key('calendar-tile')),
    );
    final habits = tester.getTopLeft(find.byKey(const Key('habits-tile')));
    final timeline = tester.getTopLeft(
      find.byKey(const Key('day-timeline-tile')),
    );
    final news = tester.getTopLeft(find.byKey(const Key('news-tile')));
    final entertainment = tester.getTopLeft(
      find.byKey(const Key('entertainment-tile')),
    );

    expect(profile.dx, closeTo(calendar.dx, 1));
    expect(calendar.dy, greaterThan(profile.dy));
    expect(habits.dx, closeTo(calendar.dx, 1));
    expect(habits.dy, greaterThan(calendar.dy));
    expect(timeline.dx, greaterThan(calendar.dx));
    expect(news.dx, closeTo(timeline.dx, 1));
    expect(news.dy, greaterThan(timeline.dy));
    expect(entertainment.dx, greaterThan(news.dx));
    expect(entertainment.dy, closeTo(timeline.dy, 1));
  });

  testWidgets('shows events and habit counts in the day timeline', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(1440, 1800));
    await tester.pumpWidget(
      buildProfileTestApp(
        repository: repository,
        clock: clock,
        calendarRepository: FakeCalendarRepository(
          events: <CalendarEvent>[
            CalendarEvent(
              id: 'event-1',
              title: 'Team sync',
              date: DateOnly(2026, 12, 11),
              color: EventColor.blue,
              description: 'Weekly planning',
              startMinutes: 600,
              endMinutes: 645,
            ),
          ],
        ),
        habitRepository: FakeHabitRepository(
          habits: <Habit>[
            Habit(
              id: 'habit-1',
              title: 'Water',
              createdAt: DateOnly(2026, 12, 1),
              completions: <DateOnly>{DateOnly(2026, 12, 11)},
            ),
            Habit(
              id: 'habit-2',
              title: 'Walk',
              createdAt: DateOnly(2026, 12, 1),
              completions: <DateOnly>{},
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('day-timeline-tile')), findsOneWidget);
    expect(find.text('Team sync'), findsOneWidget);
    expect(find.text('Weekly planning'), findsOneWidget);
    expect(find.textContaining('1 event'), findsOneWidget);
    expect(find.textContaining('2 habits'), findsOneWidget);
    expect(find.byKey(const Key('timeline-time-event-1')), findsOneWidget);
  });

  testWidgets('does not overflow at narrow and wide sizes', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));

    for (final width in <double>[360, 816, 900, 1440]) {
      await pumpDashboard(tester, Size(width, 1800));
      expect(tester.takeException(), isNull, reason: 'width $width');
      expect(find.byKey(const Key('dashboard-page')), findsOneWidget);
    }
  });
}
