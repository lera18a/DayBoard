import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/ui/widgets/section_tile.dart';
import 'package:day_board/features/calendar/presentation/calendar_bloc.dart';
import 'package:day_board/features/calendar/presentation/calendar_l10n.dart';
import 'package:day_board/features/calendar/presentation/calendar_month_grid.dart';
import 'package:day_board/l10n/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class CalendarTile extends StatelessWidget {
  const CalendarTile({super.key, this.compact = false});

  /// Uses tighter padding and flatter day cells for narrow dashboard columns.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SectionTile(
      key: const Key('calendar-tile'),
      title: l10n.calendarTitle,
      icon: Icons.calendar_month_outlined,
      padding: compact
          ? const EdgeInsets.fromLTRB(14, 12, 14, 14)
          : const EdgeInsets.all(20),
      child: BlocBuilder<CalendarBloc, CalendarState>(
        builder: (context, state) {
          if (state is CalendarLoading) {
            return const SizedBox(
              height: 240,
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (state is CalendarLoadFailure) {
            return Column(
              children: <Widget>[
                Text(
                  state.failure.localizedMessage(l10n),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    context.read<CalendarBloc>().add(const CalendarStarted());
                  },
                  child: Text(l10n.actionRetry),
                ),
              ],
            );
          }
          if (state is! CalendarReady) {
            return const SizedBox.shrink();
          }

          final locale = Localizations.localeOf(context);
          final today = DateOnly.today(context.read<CalendarBloc>().clock.now());
          final month = state.visibleMonth;

          return LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth > 480
                  ? 480.0
                  : constraints.maxWidth;
              return Align(
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: width,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              formatMonthTitle(month, locale),
                              key: const Key('calendar-month-title'),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          IconButton(
                            key: const Key('calendar-previous-month'),
                            onPressed: () {
                              context.read<CalendarBloc>().add(
                                const CalendarMonthChanged(-1),
                              );
                            },
                            tooltip: l10n.calendarPreviousMonth,
                            icon: const Icon(Icons.chevron_left),
                          ),
                          TextButton(
                            key: const Key('calendar-today'),
                            onPressed: () {
                              context.read<CalendarBloc>().add(
                                const CalendarTodaySelected(),
                              );
                            },
                            child: Text(l10n.calendarToday),
                          ),
                          IconButton(
                            key: const Key('calendar-next-month'),
                            onPressed: () {
                              context.read<CalendarBloc>().add(
                                const CalendarMonthChanged(1),
                              );
                            },
                            tooltip: l10n.calendarNextMonth,
                            icon: const Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      CalendarMonthGrid(
                        month: month,
                        selectedDate: state.selectedDate,
                        today: today,
                        hasEvents: state.hasEvents,
                        compact: compact,
                        onDaySelected: (date) {
                          context.read<CalendarBloc>().add(
                            CalendarDaySelected(date),
                          );
                        },
                      ),
                      if (state.saveFailure != null) ...<Widget>[
                        const SizedBox(height: 12),
                        Text(
                          state.saveFailure!.localizedMessage(l10n),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.error,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
