import 'dart:async';

import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/shared/day_selection/day_selection_cubit.dart';
import 'package:day_board/core/utils/clock.dart';
import 'package:day_board/core/utils/id_generator.dart';
import 'package:day_board/features/calendar/domain/calendar_event.dart';
import 'package:day_board/features/calendar/domain/calendar_event_validation.dart';
import 'package:day_board/features/calendar/domain/calendar_month.dart';
import 'package:day_board/features/calendar/domain/calendar_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class CalendarAction {
  const CalendarAction();
}

final class CalendarStarted extends CalendarAction {
  const CalendarStarted();
}

final class CalendarMonthChanged extends CalendarAction {
  const CalendarMonthChanged(this.delta);

  final int delta;
}

final class CalendarTodaySelected extends CalendarAction {
  const CalendarTodaySelected();
}

final class CalendarDaySelected extends CalendarAction {
  const CalendarDaySelected(this.date);

  final DateOnly date;
}

final class CalendarSelectedDaySynced extends CalendarAction {
  const CalendarSelectedDaySynced(this.date);

  final DateOnly date;
}

final class CalendarEventCreated extends CalendarAction {
  const CalendarEventCreated(this.draft);

  final CalendarEventDraft draft;
}

final class CalendarEventUpdated extends CalendarAction {
  const CalendarEventUpdated(this.event);

  final CalendarEvent event;
}

final class CalendarEventDeleted extends CalendarAction {
  const CalendarEventDeleted(this.id);

  final String id;
}

sealed class CalendarState {
  const CalendarState();
}

final class CalendarLoading extends CalendarState {
  const CalendarLoading();
}

final class CalendarLoadFailure extends CalendarState {
  const CalendarLoadFailure(this.failure);

  final AppFailure failure;
}

final class CalendarReady extends CalendarState {
  const CalendarReady({
    required this.events,
    required this.visibleMonth,
    required this.selectedDate,
    this.isSaving = false,
    this.saveFailure,
  });

  final List<CalendarEvent> events;
  final CalendarMonth visibleMonth;
  final DateOnly selectedDate;
  final bool isSaving;
  final AppFailure? saveFailure;

  List<CalendarEvent> get selectedDayEvents {
    return eventsForDate(events, selectedDate);
  }

  bool hasEvents(DateOnly date) {
    return events.any((event) => event.date == date);
  }
}

final class CalendarBloc extends Bloc<CalendarAction, CalendarState> {
  CalendarBloc({
    required this.repository,
    required this.idGenerator,
    required this.daySelectionCubit,
    required this.clock,
  }) : super(const CalendarLoading()) {
    on<CalendarStarted>(_onStarted);
    on<CalendarMonthChanged>(_onMonthChanged);
    on<CalendarTodaySelected>(_onTodaySelected);
    on<CalendarDaySelected>(_onDaySelected);
    on<CalendarSelectedDaySynced>(_onSelectedDaySynced);
    on<CalendarEventCreated>(_onEventCreated);
    on<CalendarEventUpdated>(_onEventUpdated);
    on<CalendarEventDeleted>(_onEventDeleted);
    _selectionSubscription = daySelectionCubit.stream.listen(
      _onExternalDaySelection,
    );
  }

  final CalendarRepository repository;
  final IdGenerator idGenerator;
  final DaySelectionCubit daySelectionCubit;
  final Clock clock;

  StreamSubscription<DateOnly>? _selectionSubscription;

  @override
  Future<void> close() async {
    await _selectionSubscription?.cancel();
    return super.close();
  }

  Future<void> _onStarted(
    CalendarStarted event,
    Emitter<CalendarState> emit,
  ) async {
    emit(const CalendarLoading());
    final result = await repository.readAll();
    final selectedDate = daySelectionCubit.state;
    result.fold(
      (failure) => emit(CalendarLoadFailure(failure)),
      (events) => emit(
        CalendarReady(
          events: List<CalendarEvent>.unmodifiable(events),
          visibleMonth: CalendarMonth.fromDate(selectedDate),
          selectedDate: selectedDate,
        ),
      ),
    );
  }

  void _onMonthChanged(
    CalendarMonthChanged event,
    Emitter<CalendarState> emit,
  ) {
    final current = state;
    if (current is! CalendarReady) {
      return;
    }
    final nextMonth = current.visibleMonth.addMonths(event.delta);
    final nextDate = nextMonth.firstDay;
    emit(
      CalendarReady(
        events: current.events,
        visibleMonth: nextMonth,
        selectedDate: nextDate,
      ),
    );
    unawaited(daySelectionCubit.select(nextDate));
  }

  void _onTodaySelected(
    CalendarTodaySelected event,
    Emitter<CalendarState> emit,
  ) {
    final current = state;
    if (current is! CalendarReady) {
      return;
    }
    final today = DateOnly.today(clock.now());
    emit(
      CalendarReady(
        events: current.events,
        visibleMonth: CalendarMonth.fromDate(today),
        selectedDate: today,
      ),
    );
    unawaited(daySelectionCubit.select(today));
  }

  void _onDaySelected(
    CalendarDaySelected event,
    Emitter<CalendarState> emit,
  ) {
    final current = state;
    if (current is! CalendarReady) {
      return;
    }
    emit(
      CalendarReady(
        events: current.events,
        visibleMonth: CalendarMonth.fromDate(event.date),
        selectedDate: event.date,
      ),
    );
    unawaited(daySelectionCubit.select(event.date));
  }

  void _onExternalDaySelection(DateOnly date) {
    add(CalendarSelectedDaySynced(date));
  }

  void _onSelectedDaySynced(
    CalendarSelectedDaySynced event,
    Emitter<CalendarState> emit,
  ) {
    final current = state;
    if (current is! CalendarReady) {
      return;
    }
    final month = CalendarMonth.fromDate(event.date);
    if (current.selectedDate == event.date && current.visibleMonth == month) {
      return;
    }
    emit(
      CalendarReady(
        events: current.events,
        visibleMonth: month,
        selectedDate: event.date,
        isSaving: current.isSaving,
        saveFailure: current.saveFailure,
      ),
    );
  }

  Future<void> _onEventCreated(
    CalendarEventCreated event,
    Emitter<CalendarState> emit,
  ) async {
    final current = state;
    if (current is! CalendarReady) {
      return;
    }
    if (validateCalendarEvent(event.draft).isNotEmpty) {
      emit(
        CalendarReady(
          events: current.events,
          visibleMonth: current.visibleMonth,
          selectedDate: current.selectedDate,
          saveFailure: const InvalidInputFailure(),
        ),
      );
      return;
    }

    final newEvent = event.draft.toEvent(idGenerator.next());
    final updated = <CalendarEvent>[...current.events, newEvent];
    emit(
      CalendarReady(
        events: List<CalendarEvent>.unmodifiable(updated),
        visibleMonth: current.visibleMonth,
        selectedDate: current.selectedDate,
        isSaving: true,
      ),
    );
    await _save(current, updated, emit);
  }

  Future<void> _onEventUpdated(
    CalendarEventUpdated event,
    Emitter<CalendarState> emit,
  ) async {
    final current = state;
    if (current is! CalendarReady) {
      return;
    }
    final index = current.events.indexWhere(
      (candidate) => candidate.id == event.event.id,
    );
    if (index < 0) {
      return;
    }

    final updated = <CalendarEvent>[...current.events];
    updated[index] = event.event;
    emit(
      CalendarReady(
        events: List<CalendarEvent>.unmodifiable(updated),
        visibleMonth: current.visibleMonth,
        selectedDate: current.selectedDate,
        isSaving: true,
      ),
    );
    await _save(current, updated, emit);
  }

  Future<void> _onEventDeleted(
    CalendarEventDeleted event,
    Emitter<CalendarState> emit,
  ) async {
    final current = state;
    if (current is! CalendarReady) {
      return;
    }
    final updated = current.events
        .where((candidate) => candidate.id != event.id)
        .toList();
    if (updated.length == current.events.length) {
      return;
    }

    emit(
      CalendarReady(
        events: List<CalendarEvent>.unmodifiable(updated),
        visibleMonth: current.visibleMonth,
        selectedDate: current.selectedDate,
        isSaving: true,
      ),
    );
    await _save(current, updated, emit);
  }

  Future<void> _save(
    CalendarReady previous,
    List<CalendarEvent> updated,
    Emitter<CalendarState> emit,
  ) async {
    final result = await repository.saveAll(updated);
    result.fold(
      (failure) => emit(
        CalendarReady(
          events: List<CalendarEvent>.unmodifiable(updated),
          visibleMonth: previous.visibleMonth,
          selectedDate: previous.selectedDate,
          saveFailure: failure,
        ),
      ),
      (_) => emit(
        CalendarReady(
          events: List<CalendarEvent>.unmodifiable(updated),
          visibleMonth: previous.visibleMonth,
          selectedDate: previous.selectedDate,
        ),
      ),
    );
  }
}
