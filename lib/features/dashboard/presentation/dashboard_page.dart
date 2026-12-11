import 'package:day_board/features/calendar/presentation/calendar_tile.dart';
import 'package:day_board/features/calendar/presentation/events_of_day_tile.dart';
import 'package:day_board/features/habits/presentation/habits_tile.dart';
import 'package:day_board/features/news/presentation/news_tile.dart';
import 'package:day_board/features/profile/presentation/profile_tiles_view.dart';
import 'package:day_board/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('dashboard-page'),
      appBar: AppBar(title: Text(context.l10n.appName)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  ProfileTilesView(),
                  SizedBox(height: 16),
                  CalendarTile(),
                  SizedBox(height: 16),
                  EventsOfDayTile(),
                  SizedBox(height: 16),
                  HabitsTile(),
                  SizedBox(height: 16),
                  NewsTile(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
