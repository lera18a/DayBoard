import 'package:day_board/core/domain/interest.dart';
import 'package:day_board/core/ui/widgets/theme_toggle_button.dart';
import 'package:day_board/core/domain/zodiac_sign.dart';
import 'package:day_board/features/calendar/presentation/calendar_tile.dart';
import 'package:day_board/features/calendar/presentation/events_of_day_tile.dart';
import 'package:day_board/features/entertainment/presentation/entertainment_bloc.dart';
import 'package:day_board/features/entertainment/presentation/entertainment_tile.dart';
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
  bool _entertainmentStarted = false;
  String? _locale;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _bootstrapNews();
      _bootstrapEntertainment();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context).languageCode;
    if (_locale == null) {
      _locale = locale;
    } else if (_locale != locale) {
      _locale = locale;
      if (_entertainmentStarted) {
        context.read<EntertainmentBloc>().add(
          EntertainmentLocaleChanged(locale),
        );
      }
    }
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

  void _bootstrapEntertainment() {
    if (!mounted || _entertainmentStarted) {
      return;
    }
    final sign = _profileSign(context.read<ProfileBloc>().state);
    if (sign == null) {
      return;
    }
    _entertainmentStarted = true;
    context.read<EntertainmentBloc>().add(EntertainmentSignChanged(sign));
  }

  Set<Interest>? _profileInterests(ProfileState state) {
    if (state is ProfileLoaded && state.profile != null) {
      return state.profile!.interests;
    }
    return null;
  }

  ZodiacSign? _profileSign(ProfileState state) {
    if (state is ProfileLoaded && state.profile != null) {
      return state.profile!.zodiac;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileBloc, ProfileState>(
      listenWhen: (previous, next) {
        final previousInterests = _profileInterests(previous);
        final nextInterests = _profileInterests(next);
        final interestsChanged =
            previousInterests != null &&
            nextInterests != null &&
            !setEquals(previousInterests, nextInterests);
        return interestsChanged || _profileSign(previous) != _profileSign(next);
      },
      listener: (context, state) {
        if (!_newsStarted) {
          _bootstrapNews();
        }
        if (!_entertainmentStarted) {
          _bootstrapEntertainment();
        }
        final interests = _profileInterests(state);
        if (_newsStarted && interests != null) {
          context.read<NewsBloc>().add(NewsInterestsChanged(interests));
        }
        final sign = _profileSign(state);
        if (_entertainmentStarted && sign != null) {
          context.read<EntertainmentBloc>().add(
            EntertainmentSignChanged(sign),
          );
        }
      },
      child: Scaffold(
        key: const Key('dashboard-page'),
        appBar: AppBar(
          title: Text(context.l10n.appName),
          actions: const <Widget>[ThemeToggleButton()],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1400),
                child: const _DashboardLayout(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardLayout extends StatelessWidget {
  const _DashboardLayout();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoColumns = constraints.maxWidth >= 760;
        final wide = constraints.maxWidth >= 1180;

        const profile = ProfileTilesView();
        const calendar = CalendarTile(compact: true);

        if (!twoColumns) {
          return const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ProfileTilesView(),
              SizedBox(height: 16),
              CalendarTile(compact: true),
              SizedBox(height: 16),
              _HabitsAndEvents(),
              SizedBox(height: 16),
              NewsTile(),
              SizedBox(height: 16),
              EntertainmentTile(),
            ],
          );
        }

        final calendarWidth = wide ? 360.0 : 320.0;
        final sidebarWidth = wide ? 400.0 : 360.0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              key: const Key('dashboard-top-row'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(
                  key: const Key('dashboard-calendar-slot'),
                  width: calendarWidth,
                  child: calendar,
                ),
                const SizedBox(width: 16),
                const Expanded(child: profile),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              key: const Key('dashboard-content-row'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: const <Widget>[
                      _HabitsAndEvents(),
                      SizedBox(height: 16),
                      NewsTile(),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  key: const Key('dashboard-side-column'),
                  width: sidebarWidth,
                  child: const EntertainmentTile(),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _HabitsAndEvents extends StatelessWidget {
  const _HabitsAndEvents();

  @override
  Widget build(BuildContext context) {
    return const Column(
      key: Key('dashboard-main-column'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        HabitsTile(),
        SizedBox(height: 16),
        EventsOfDayTile(),
      ],
    );
  }
}
