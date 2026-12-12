import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/ui/theme/app_colors.dart';
import 'package:day_board/core/ui/widgets/section_tile.dart';
import 'package:day_board/features/calendar/domain/calendar_event.dart';
import 'package:day_board/features/calendar/presentation/calendar_bloc.dart';
import 'package:day_board/features/calendar/presentation/calendar_l10n.dart';
import 'package:day_board/features/calendar/presentation/event_form_sheet.dart';
import 'package:day_board/features/habits/presentation/habits_bloc.dart';
import 'package:day_board/l10n/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class DayTimelineTile extends StatelessWidget {
  const DayTimelineTile({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SectionTile(
      key: const Key('day-timeline-tile'),
      title: l10n.timelineTitle,
      icon: Icons.timeline_outlined,
      action: TextButton.icon(
        key: const Key('timeline-add-event'),
        onPressed: () => showEventFormSheet(context),
        icon: const Icon(Icons.add, size: 18),
        label: Text(l10n.calendarAddEvent),
      ),
      child: BlocBuilder<CalendarBloc, CalendarState>(
        builder: (context, calendarState) {
          if (calendarState is CalendarLoading) {
            return const SizedBox(
              height: 180,
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (calendarState is CalendarLoadFailure) {
            return Column(
              children: <Widget>[
                Text(
                  calendarState.failure.localizedMessage(l10n),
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
          if (calendarState is! CalendarReady) {
            return const SizedBox.shrink();
          }

          final locale = Localizations.localeOf(context);
          final events = <CalendarEvent>[...calendarState.selectedDayEvents]
            ..sort((first, second) {
              final firstStart = first.startMinutes ?? -1;
              final secondStart = second.startMinutes ?? -1;
              return firstStart.compareTo(secondStart);
            });

          return BlocBuilder<HabitsBloc, HabitsState>(
            builder: (context, habitsState) {
              final habitCount = habitsState is HabitsReady
                  ? habitsState.habits.length
                  : 0;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    formatDayHeading(calendarState.selectedDate, locale),
                    key: const Key('timeline-day-title'),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${l10n.timelineEventsCount(events.length)} · '
                    '${l10n.timelineHabitsCount(habitCount)}',
                    key: const Key('timeline-summary'),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: context.appColors.muted,
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (events.isEmpty)
                    _TimelineEmpty(
                      onAdd: () => showEventFormSheet(context),
                    )
                  else
                    _TimelineEvents(events: events),
                  if (calendarState.saveFailure != null) ...<Widget>[
                    const SizedBox(height: 10),
                    Text(
                      calendarState.saveFailure!.localizedMessage(l10n),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _TimelineEvents extends StatelessWidget {
  const _TimelineEvents({required this.events});

  final List<CalendarEvent> events;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        Positioned(
          left: 66,
          top: 8,
          bottom: 8,
          child: Container(
            width: 1,
            color: context.appColors.border,
          ),
        ),
        Column(
          children: <Widget>[
            for (var index = 0; index < events.length; index++)
              Padding(
                padding: EdgeInsets.only(
                  bottom: index == events.length - 1 ? 0 : 20,
                ),
                child: _TimelineRow(event: events[index]),
              ),
          ],
        ),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.event});

  final CalendarEvent event;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final time = event.startMinutes == null
        ? l10n.calendarAllDay
        : formatMinutes(event.startMinutes!, context);
    final range = formatEventTime(event, context, l10n);

    return InkWell(
      key: Key('timeline-event-${event.id}'),
      onTap: () => showEventFormSheet(context, event: event),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              width: 54,
              child: Text(
                time,
                key: Key('timeline-time-${event.id}'),
                textAlign: TextAlign.right,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: context.appColors.muted,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Container(
                key: Key('timeline-dot-${event.id}'),
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: event.color.color(context.appColors),
                  shape: BoxShape.circle,
                  border: Border.all(color: context.appColors.surface, width: 2),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    event.title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (event.description.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 3),
                    Text(
                      event.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: context.appColors.muted,
                      ),
                    ),
                  ],
                  const SizedBox(height: 3),
                  Text(
                    range,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: context.appColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineEmpty extends StatelessWidget {
  const _TimelineEmpty({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Container(
      key: const Key('timeline-empty'),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.appColors.softSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.appColors.border),
      ),
      child: Column(
        children: <Widget>[
          Icon(
            Icons.event_available_outlined,
            color: context.appColors.primary,
          ),
          const SizedBox(height: 8),
          Text(l10n.timelineEmptyTitle, style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          Text(
            l10n.timelineEmptyBody,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: context.appColors.muted,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            onPressed: onAdd,
            icon: const Icon(Icons.add, size: 18),
            label: Text(l10n.calendarAddEvent),
          ),
        ],
      ),
    );
  }
}
