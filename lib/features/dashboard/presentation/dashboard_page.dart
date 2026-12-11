import 'package:day_board/core/domain/interest.dart';
import 'package:day_board/features/calendar/presentation/calendar_tile.dart';
import 'package:day_board/features/calendar/presentation/events_of_day_tile.dart';
import 'package:day_board/features/habits/presentation/habits_tile.dart';
import 'package:day_board/features/news/presentation/news_bloc.dart';
import 'package:day_board/features/news/presentation/news_tile.dart';
import 'package:day_board/features/profile/presentation/profile_bloc.dart';
import 'package:day_board/features/profile/presentation/profile_tiles_view.dart';
import 'package:day_board/l10n/l10n.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  bool _newsStarted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrapNews());
  }

  void _bootstrapNews() {
    if (!mounted || _newsStarted) {
      return;
    }
    final profile = _profileInterests(context.read<ProfileBloc>().state);
    if (profile == null) {
      return;
    }
    _newsStarted = true;
    final news = context.read<NewsBloc>();
    news.add(
      NewsConfigured(
        locale: Localizations.localeOf(context).languageCode,
        interests: profile,
      ),
    );
    news.add(const NewsStarted());
  }

  Set<Interest>? _profileInterests(ProfileState state) {
    if (state is ProfileLoaded && state.profile != null) {
      return state.profile!.interests;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileBloc, ProfileState>(
      listenWhen: (previous, next) {
        final previousInterests = _profileInterests(previous);
        final nextInterests = _profileInterests(next);
        if (previousInterests == null || nextInterests == null) {
          return false;
        }
        return !setEquals(previousInterests, nextInterests);
      },
      listener: (context, state) {
        if (!_newsStarted) {
          _bootstrapNews();
          return;
        }
        final interests = _profileInterests(state);
        if (interests != null) {
          context.read<NewsBloc>().add(NewsInterestsChanged(interests));
        }
      },
      child: Scaffold(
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
      ),
    );
  }
}
