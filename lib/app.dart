import 'package:day_board/core/di/dependency_injector.dart';
import 'package:day_board/core/settings/locale_cubit.dart';
import 'package:day_board/core/settings/theme_cubit.dart';
import 'package:day_board/core/shared/day_selection/day_selection_cubit.dart';
import 'package:day_board/core/ui/theme/app_theme.dart';
import 'package:day_board/features/calendar/presentation/calendar_bloc.dart';
import 'package:day_board/features/entertainment/presentation/entertainment_bloc.dart';
import 'package:day_board/features/habits/presentation/habits_bloc.dart';
import 'package:day_board/features/news/presentation/news_bloc.dart';
import 'package:day_board/features/profile/presentation/profile_bloc.dart';
import 'package:day_board/features/profile/presentation/profile_gate.dart';
import 'package:day_board/l10n/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class DayBoardApp extends StatelessWidget {
  const DayBoardApp({
    super.key,
    required this.dependencies,
    this.locale,
  });

  final DependencyInjector dependencies;
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<ThemeCubit>(
          create: (_) => ThemeCubit(dependencies.themeModeRepository)..load(),
        ),
        BlocProvider<LocaleCubit>(
          create: (_) => LocaleCubit(
            dependencies.localeRepository,
            initial: locale ?? const Locale('ru'),
          )..load(),
        ),
        BlocProvider<DaySelectionCubit>(
          create: (_) => DaySelectionCubit(
            repository: dependencies.selectedDayRepository,
            clock: dependencies.clock,
          )..load(),
        ),
        BlocProvider<CalendarBloc>(
          create: (context) => CalendarBloc(
            repository: dependencies.calendarRepository,
            idGenerator: dependencies.idGenerator,
            daySelectionCubit: context.read<DaySelectionCubit>(),
            clock: dependencies.clock,
          )..add(const CalendarStarted()),
        ),
        BlocProvider<HabitsBloc>(
          create: (context) => HabitsBloc(
            repository: dependencies.habitRepository,
            idGenerator: dependencies.idGenerator,
            daySelectionCubit: context.read<DaySelectionCubit>(),
            clock: dependencies.clock,
          )..add(const HabitsStarted()),
        ),
        BlocProvider<NewsBloc>(
          create: (_) => NewsBloc(
            repository: dependencies.newsRepository,
            marksRepository: dependencies.newsMarksRepository,
            config: dependencies.config,
            clock: dependencies.clock,
            initialLocale: (locale ?? const Locale('ru')).languageCode,
          ),
        ),
        BlocProvider<EntertainmentBloc>(
          create: (_) => EntertainmentBloc(
            horoscopeClient: dependencies.horoscopeSource,
            horoscopeCache: dependencies.horoscopeCacheRepository,
            repository: dependencies.entertainmentRepository,
            clock: dependencies.clock,
            initialLanguage: (locale ?? const Locale('ru')).languageCode,
          )..add(const EntertainmentStarted()),
        ),
        BlocProvider<ProfileBloc>(
          create: (_) => ProfileBloc(
            repository: dependencies.profileRepository,
            clock: dependencies.clock,
          )..add(const ProfileStarted()),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return BlocBuilder<LocaleCubit, Locale>(
            builder: (context, activeLocale) {
              return MaterialApp(
                title: 'Day Board',
                debugShowCheckedModeBanner: false,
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
}
