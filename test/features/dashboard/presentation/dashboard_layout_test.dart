import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/domain/interest.dart';
import 'package:day_board/features/profile/domain/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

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

  testWidgets('places calendar left of profile and horoscope right of news', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpDashboard(tester, const Size(1440, 1800));

    expect(tester.takeException(), isNull);

    final calendar = tester.getTopLeft(
      find.byKey(const Key('calendar-tile')),
    );
    final profile = tester.getTopLeft(
      find.byKey(const Key('profile-identity-tile')),
    );
    expect(calendar.dx, lessThan(profile.dx));
    expect((calendar.dy - profile.dy).abs(), lessThan(40));

    final habits = tester.getTopLeft(find.byKey(const Key('habits-tile')));
    final events = tester.getTopLeft(
      find.byKey(const Key('events-of-day-tile')),
    );
    final news = tester.getTopLeft(find.byKey(const Key('news-tile')));
    final entertainment = tester.getTopLeft(
      find.byKey(const Key('entertainment-tile')),
    );

    expect(habits.dx, closeTo(events.dx, 1));
    expect(events.dy, greaterThan(habits.dy));
    expect(news.dx, closeTo(habits.dx, 1));
    expect(news.dy, greaterThan(events.dy));
    expect(entertainment.dx, greaterThan(news.dx));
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
