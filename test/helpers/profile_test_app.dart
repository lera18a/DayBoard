import 'package:day_board/core/config/app_config.dart';
import 'package:day_board/core/settings/locale_cubit.dart';
import 'package:day_board/core/settings/locale_repository.dart';
import 'package:day_board/core/settings/theme_cubit.dart';
import 'package:day_board/core/settings/theme_mode_repository.dart';
import 'package:day_board/core/shared/day_selection/day_selection_cubit.dart';
import 'package:day_board/core/shared/day_selection/selected_day_repository.dart';
import 'package:day_board/core/ui/theme/app_theme.dart';
import 'package:day_board/core/utils/clock.dart';
import 'package:day_board/core/utils/id_generator.dart';
import 'package:day_board/features/calendar/domain/calendar_repository.dart';
import 'package:day_board/features/calendar/presentation/calendar_bloc.dart';
import 'package:day_board/features/habits/domain/habit_repository.dart';
import 'package:day_board/features/habits/presentation/habits_bloc.dart';
import 'package:day_board/features/entertainment/presentation/entertainment_bloc.dart';
import 'package:day_board/features/news/domain/news_repository.dart';
import 'package:day_board/features/news/presentation/news_bloc.dart';
import 'package:day_board/features/profile/domain/profile_repository.dart';
import 'package:day_board/features/profile/presentation/profile_bloc.dart';
import 'package:day_board/features/profile/presentation/profile_gate.dart';
import 'package:day_board/l10n/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_calendar_repository.dart';
import 'fake_entertainment_repositories.dart';
import 'fake_habit_repository.dart';
import 'fake_horoscope_source.dart';
import 'fake_news_marks_repository.dart';
import 'fake_news_repository.dart';
import 'fake_selected_day_repository.dart';
import 'in_memory_key_value_store.dart';

Widget buildProfileTestApp({
  required ProfileRepository repository,
  required Clock clock,
  CalendarRepository? calendarRepository,
  HabitRepository? habitRepository,
  NewsRepository? newsRepository,
  SelectedDayRepository? selectedDayRepository,
  Locale locale = const Locale('en'),
}) {
  final calendar = calendarRepository ?? FakeCalendarRepository();
  final habits = habitRepository ?? FakeHabitRepository();
  final news = newsRepository ?? FakeNewsRepository();
  final newsMarks = FakeNewsMarksRepository();
  final entertainment = FakeEntertainmentRepository();
  final horoscopeCache = FakeHoroscopeCache();
  final horoscopeSource = FakeHoroscopeSource();
  final selectedDay = selectedDayRepository ?? FakeSelectedDayRepository();

  return MultiBlocProvider(
    providers: [
      BlocProvider<ThemeCubit>(
        create: (_) => ThemeCubit(
          LocalThemeModeRepository(InMemoryKeyValueStore()),
        )..load(),
      ),
      BlocProvider<LocaleCubit>(
        create: (_) => LocaleCubit(
          LocalLocaleRepository(InMemoryKeyValueStore()),
          initial: locale,
        )..load(),
      ),
      BlocProvider<DaySelectionCubit>(
        create: (_) => DaySelectionCubit(
          repository: selectedDay,
          clock: clock,
        )..load(),
      ),
      BlocProvider<CalendarBloc>(
        create: (context) => CalendarBloc(
          repository: calendar,
          idGenerator: TimestampIdGenerator(clock: clock),
          daySelectionCubit: context.read<DaySelectionCubit>(),
          clock: clock,
        )..add(const CalendarStarted()),
      ),
      BlocProvider<HabitsBloc>(
        create: (context) => HabitsBloc(
          repository: habits,
          idGenerator: TimestampIdGenerator(clock: clock),
          daySelectionCubit: context.read<DaySelectionCubit>(),
          clock: clock,
        )..add(const HabitsStarted()),
      ),
      BlocProvider<NewsBloc>(
        create: (_) => NewsBloc(
          repository: news,
          marksRepository: newsMarks,
          config: const AppConfig(
            currentsApiKey: '',
          ),
          clock: clock,
          initialLocale: locale.languageCode,
        ),
      ),
      BlocProvider<EntertainmentBloc>(
        create: (_) => EntertainmentBloc(
          horoscopeClient: horoscopeSource,
          horoscopeCache: horoscopeCache,
          repository: entertainment,
          clock: clock,
          initialLanguage: locale.languageCode,
        )..add(const EntertainmentStarted()),
      ),
      BlocProvider<ProfileBloc>(
        create: (_) => ProfileBloc(repository: repository, clock: clock)
          ..add(const ProfileStarted()),
      ),
    ],
    child: BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, themeMode) {
        return BlocBuilder<LocaleCubit, Locale>(
          builder: (context, activeLocale) {
            return MaterialApp(
              theme: buildAppTheme(),
              darkTheme: buildDarkAppTheme(),
              themeMode: themeMode,
              locale: activeLocale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              home: const ProfileGate(),
            );
          },
        );
      },
    ),
  );
}
