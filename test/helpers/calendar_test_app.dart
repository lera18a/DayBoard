import 'package:day_board/core/shared/day_selection/day_selection_cubit.dart';
import 'package:day_board/core/shared/day_selection/selected_day_repository.dart';
import 'package:day_board/core/ui/theme/app_theme.dart';
import 'package:day_board/core/utils/clock.dart';
import 'package:day_board/core/utils/id_generator.dart';
import 'package:day_board/features/calendar/domain/calendar_repository.dart';
import 'package:day_board/features/calendar/presentation/calendar_bloc.dart';
import 'package:day_board/features/calendar/presentation/calendar_tile.dart';
import 'package:day_board/features/calendar/presentation/events_of_day_tile.dart';
import 'package:day_board/l10n/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

Widget buildCalendarTestApp({
  required CalendarRepository repository,
  required SelectedDayRepository selectedDayRepository,
  required Clock clock,
  Locale locale = const Locale('en'),
  Widget? body,
}) {
  return MultiBlocProvider(
    providers: [
      BlocProvider<DaySelectionCubit>(
        create: (_) => DaySelectionCubit(
          repository: selectedDayRepository,
          clock: clock,
        )..load(),
      ),
      BlocProvider<CalendarBloc>(
        create: (context) => CalendarBloc(
          repository: repository,
          idGenerator: TimestampIdGenerator(clock: clock),
          daySelectionCubit: context.read<DaySelectionCubit>(),
          clock: clock,
        )..add(const CalendarStarted()),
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
      home: Scaffold(
        appBar: AppBar(title: const Text('Day Board')),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child:
                body ??
                const Column(
                  children: <Widget>[
                    CalendarTile(),
                    SizedBox(height: 16),
                    EventsOfDayTile(),
                  ],
                ),
          ),
        ),
      ),
    ),
  );
}
