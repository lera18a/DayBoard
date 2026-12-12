import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/ui/theme/app_colors.dart';
import 'package:day_board/core/ui/widgets/section_tile.dart';
import 'package:day_board/features/calendar/domain/calendar_event.dart';
import 'package:day_board/features/calendar/presentation/calendar_bloc.dart';
import 'package:day_board/features/calendar/presentation/calendar_l10n.dart';
import 'package:day_board/features/calendar/presentation/event_form_sheet.dart';
import 'package:day_board/l10n/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class EventsOfDayTile extends StatelessWidget {
  const EventsOfDayTile({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SectionTile(
      key: const Key('events-of-day-tile'),
      title: l10n.calendarEventsTitle,
      icon: Icons.event_note_outlined,
      action: TextButton.icon(
        key: const Key('events-add-button'),
        onPressed: () => showEventFormSheet(context),
        icon: Icon(Icons.add, size: 18),
        label: Text(l10n.calendarAddEvent),
      ),
      child: BlocBuilder<CalendarBloc, CalendarState>(
        builder: (context, state) {
          if (state is CalendarLoading) {
            return const SizedBox(
              height: 120,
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
          final events = state.selectedDayEvents;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                formatDayHeading(state.selectedDate, locale),
                key: const Key('events-day-title'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              if (events.isEmpty)
                _EmptyDay(
                  onAdd: () => showEventFormSheet(context),
                )
              else
                ...events.map(
                  (event) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _EventRow(
                      event: event,
                      onTap: () => showEventFormSheet(context, event: event),
                    ),
                  ),
                ),
              if (state.saveFailure != null) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  state.saveFailure!.localizedMessage(l10n),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _EmptyDay extends StatelessWidget {
  const _EmptyDay({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      key: const Key('events-empty-state'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.appColors.softSurface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: <Widget>[
          Text(
            l10n.calendarNoEvents,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 10),
          FilledButton.tonalIcon(
            onPressed: onAdd,
            icon: Icon(Icons.add, size: 18),
            label: Text(l10n.calendarAddEvent),
          ),
        ],
      ),
    );
  }
}

class _EventRow extends StatelessWidget {
  const _EventRow({required this.event, required this.onTap});

  final CalendarEvent event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: Key('event-item-${event.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: context.appColors.softSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: context.appColors.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 4,
                height: 40,
                decoration: BoxDecoration(
                  color: event.color.color(context.appColors),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      event.title,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatEventTime(event, context, l10n),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (event.description.trim().isNotEmpty) ...<Widget>[
                      const SizedBox(height: 4),
                      Text(
                        event.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
