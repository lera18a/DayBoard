import 'dart:math' as math;

import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/ui/theme/app_colors.dart';
import 'package:day_board/features/calendar/domain/calendar_event.dart';
import 'package:day_board/features/calendar/domain/calendar_event_validation.dart';
import 'package:day_board/features/calendar/domain/event_color.dart';
import 'package:day_board/features/calendar/presentation/calendar_bloc.dart';
import 'package:day_board/features/calendar/presentation/calendar_l10n.dart';
import 'package:day_board/l10n/app_localizations.dart';
import 'package:day_board/l10n/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showEventFormSheet(
  BuildContext context, {
  CalendarEvent? event,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => EventFormSheet(event: event),
  );
}

class EventFormSheet extends StatefulWidget {
  const EventFormSheet({super.key, this.event});

  final CalendarEvent? event;

  @override
  State<EventFormSheet> createState() => _EventFormSheetState();
}

class _EventFormSheetState extends State<EventFormSheet> {
  late final CalendarBloc _bloc;
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late DateOnly _date;
  late bool _allDay;
  late int? _startMinutes;
  late int? _endMinutes;
  late EventColor _color;
  bool _showErrors = false;

  @override
  void initState() {
    super.initState();
    _bloc = context.read<CalendarBloc>();
    final event = widget.event;
    final state = _bloc.state;
    final selectedDate = state is CalendarReady
        ? state.selectedDate
        : DateOnly.today(_bloc.clock.now());

    _titleController = TextEditingController(text: event?.title ?? '');
    _descriptionController = TextEditingController(
      text: event?.description ?? '',
    );
    _date = event?.date ?? selectedDate;
    _allDay = event?.isAllDay ?? false;
    _startMinutes = event?.startMinutes ?? (event == null ? _defaultStart() : null);
    _endMinutes = event?.endMinutes;
    _color = event?.color ?? EventColor.purple;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  int _defaultStart() {
    final hour = math.min(_bloc.clock.now().hour + 1, 23);
    return hour * 60;
  }

  CalendarEventDraft get _draft {
    return CalendarEventDraft(
      title: _titleController.text,
      date: _date,
      color: _color,
      description: _descriptionController.text,
      startMinutes: _allDay ? null : _startMinutes,
      endMinutes: _allDay ? null : _endMinutes,
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.toDateTime(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
    );
    if (picked != null) {
      setState(() {
        _date = DateOnly.fromDateTime(picked);
      });
    }
  }

  Future<void> _pickStart() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _timeOfDay(_startMinutes ?? _defaultStart())!,
    );
    if (picked != null) {
      setState(() {
        _startMinutes = picked.hour * 60 + picked.minute;
      });
    }
  }

  Future<void> _pickEnd() async {
    final start = _startMinutes;
    if (start == null) {
      return;
    }
    final fallback = math.min(start + 60, minutesPerDay - 1);
    final picked = await showTimePicker(
      context: context,
      initialTime: _timeOfDay(_endMinutes ?? fallback)!,
    );
    if (picked != null) {
      setState(() {
        _endMinutes = picked.hour * 60 + picked.minute;
      });
    }
  }

  TimeOfDay? _timeOfDay(int minutes) {
    return TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
  }

  void _onAllDayChanged(bool value) {
    setState(() {
      _allDay = value;
      if (value) {
        _startMinutes = null;
        _endMinutes = null;
      } else {
        _startMinutes ??= _defaultStart();
      }
    });
  }

  void _save() {
    setState(() {
      _showErrors = true;
    });
    final draft = _draft;
    if (validateCalendarEvent(draft).isNotEmpty) {
      return;
    }

    final event = widget.event;
    if (event == null) {
      _bloc.add(CalendarEventCreated(draft));
    } else {
      _bloc.add(
        CalendarEventUpdated(
          event.copyWith(
            title: draft.title.trim(),
            date: draft.date,
            color: draft.color,
            description: draft.description.trim(),
            startMinutes: draft.startMinutes,
            endMinutes: draft.endMinutes,
            clearTimes: draft.isAllDay,
          ),
        ),
      );
    }
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final event = widget.event;
    if (event == null) {
      return;
    }
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.calendarDeleteEvent),
        content: Text(l10n.calendarDeleteEventConfirm),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      _bloc.add(CalendarEventDeleted(event.id));
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final errors = validateCalendarEvent(_draft);
    final titleError = _showErrors && errors.contains(EventValidationError.titleRequired)
        ? l10n.calendarEventTitleRequired
        : _showErrors && errors.contains(EventValidationError.titleTooLong)
        ? l10n.calendarEventTitleTooLong
        : null;
    final descriptionError =
        _showErrors && errors.contains(EventValidationError.descriptionTooLong)
        ? l10n.calendarDescriptionTooLong
        : null;
    final timeError = _timeError(l10n, errors);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      widget.event == null
                          ? l10n.calendarNewEvent
                          : l10n.calendarEditEvent,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: l10n.actionClose,
                    icon: Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                key: const Key('event-title-field'),
                controller: _titleController,
                maxLength: maxEventTitleLength,
                textInputAction: TextInputAction.next,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l10n.calendarEventTitle,
                  counterText: '',
                  errorText: titleError,
                ),
              ),
              const SizedBox(height: 12),
              InkWell(
                key: const Key('event-date-field'),
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(14),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: l10n.calendarEventDate,
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.event_outlined,
                        size: 18,
                        color: context.appColors.muted,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          formatDateLong(_date, locale),                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                key: const Key('event-all-day-switch'),
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.calendarAllDay),
                value: _allDay,
                onChanged: _onAllDayChanged,
              ),
              if (!_allDay) ...<Widget>[
                const SizedBox(height: 4),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _TimeField(
                        fieldKey: const Key('event-start-field'),
                        label: l10n.calendarStartTime,
                        value: _startMinutes == null
                            ? null
                            : formatMinutes(_startMinutes!, context),
                        onTap: _pickStart,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _TimeField(
                        fieldKey: const Key('event-end-field'),
                        label: l10n.calendarEndTime,
                        value: _endMinutes == null
                            ? null
                            : formatMinutes(_endMinutes!, context),
                        hint: l10n.calendarNoEndTime,
                        onTap: _startMinutes == null ? null : _pickEnd,
                      ),
                    ),
                  ],
                ),
                if (timeError != null) ...<Widget>[
                  const SizedBox(height: 8),
                  Text(
                    timeError,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ],
              ],
              const SizedBox(height: 12),
              TextField(
                key: const Key('event-description-field'),
                controller: _descriptionController,
                maxLength: maxEventDescriptionLength,
                maxLines: 3,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l10n.calendarDescription,
                  hintText: l10n.calendarDescriptionHint,
                  counterText: '',
                  errorText: descriptionError,
                ),
              ),
              const SizedBox(height: 16),
              Text(l10n.calendarColor, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: EventColor.values
                    .map(
                      (color) => Semantics(
                        button: true,
                        selected: _color == color,
                        label: color.label(l10n),
                        child: InkWell(
                          key: Key('event-color-${color.name}'),
                          onTap: () {
                            setState(() {
                              _color = color;
                            });
                          },
                          customBorder: const CircleBorder(),
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: color.color(context.appColors),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _color == color
                                    ? context.appColors.ink
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: _color == color
                                ? Icon(
                                    Icons.check,
                                    size: 18,
                                    color: ThemeData.estimateBrightnessForColor(
                                              color.color(context.appColors),
                                            ) ==
                                            Brightness.dark
                                        ? Colors.white
                                        : AppColors.ink,
                                  )
                                : null,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 24),
              Row(
                children: <Widget>[
                  if (widget.event != null)
                    TextButton(
                      key: const Key('event-delete-button'),
                      onPressed: _delete,
                      style: TextButton.styleFrom(
                        foregroundColor: theme.colorScheme.error,
                      ),
                      child: Text(l10n.calendarDeleteEvent),
                    ),
                  const Spacer(),
                  FilledButton(
                    key: const Key('event-save-button'),
                    onPressed: _save,
                    child: Text(l10n.actionSave),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? _timeError(
    AppLocalizations l10n,
    List<EventValidationError> errors,
  ) {
    final hasVisibleOrderError =
        _startMinutes != null &&
        _endMinutes != null &&
        _endMinutes! <= _startMinutes!;
    if (!_showErrors && !hasVisibleOrderError) {
      return null;
    }
    if (errors.contains(EventValidationError.endNotAfterStart)) {
      return l10n.calendarEndBeforeStart;
    }
    if (errors.contains(EventValidationError.endWithoutStart)) {
      return l10n.calendarEndWithoutStart;
    }
    return null;
  }
}

class _TimeField extends StatelessWidget {
  const _TimeField({
    required this.fieldKey,
    required this.label,
    required this.onTap,
    this.value,
    this.hint,
  });

  final Key fieldKey;
  final String label;
  final String? value;
  final String? hint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return InkWell(
      key: fieldKey,
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          enabled: enabled,
        ),
        child: Row(
          children: <Widget>[
            Icon(
              Icons.schedule_outlined,
              size: 18,
              color: enabled ? context.appColors.muted : Theme.of(context).disabledColor,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                value ?? hint ?? '',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: enabled
                      ? null
                      : Theme.of(context).disabledColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
