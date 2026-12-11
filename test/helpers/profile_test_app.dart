import 'package:day_board/core/shared/day_selection/day_selection_cubit.dart';
import 'package:day_board/core/shared/day_selection/selected_day_repository.dart';
import 'package:day_board/core/ui/theme/app_theme.dart';
import 'package:day_board/core/utils/clock.dart';
import 'package:day_board/core/utils/id_generator.dart';
import 'package:day_board/features/calendar/domain/calendar_repository.dart';
import 'package:day_board/features/calendar/presentation/calendar_bloc.dart';
import 'package:day_board/features/profile/domain/profile_repository.dart';
import 'package:day_board/features/profile/presentation/profile_bloc.dart';
import 'package:day_board/features/profile/presentation/profile_gate.dart';
import 'package:day_board/l10n/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_calendar_repository.dart';
import 'fake_selected_day_repository.dart';

Widget buildProfileTestApp({
  required ProfileRepository repository,
  required Clock clock,
  CalendarRepository? calendarRepository,
  SelectedDayRepository? selectedDayRepository,
  Locale locale = const Locale('en'),
}) {
  final calendar = calendarRepository ?? FakeCalendarRepository();
  final selectedDay = selectedDayRepository ?? FakeSelectedDayRepository();

  return MultiBlocProvider(
    providers: [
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
      BlocProvider<ProfileBloc>(
        create: (_) => ProfileBloc(repository: repository, clock: clock)
          ..add(const ProfileStarted()),
      ),
    ],
    child: MaterialApp(
      theme: buildAppTheme(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: const ProfileGate(),
    ),
  );
}
