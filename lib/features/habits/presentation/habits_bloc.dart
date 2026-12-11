import 'dart:async';

import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/shared/day_selection/day_selection_cubit.dart';
import 'package:day_board/core/utils/clock.dart';
import 'package:day_board/core/utils/id_generator.dart';
import 'package:day_board/features/habits/domain/habit.dart';
import 'package:day_board/features/habits/domain/habit_repository.dart';
import 'package:day_board/features/habits/domain/habit_validation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class HabitsAction {
  const HabitsAction();
}

final class HabitsStarted extends HabitsAction {
  const HabitsStarted();
}

final class HabitsSelectedDaySynced extends HabitsAction {
  const HabitsSelectedDaySynced(this.date);

  final DateOnly date;
}

final class HabitCreated extends HabitsAction {
  const HabitCreated(this.title);

  final String title;
}

final class HabitRenamed extends HabitsAction {
  const HabitRenamed({required this.id, required this.title});

  final String id;
  final String title;
}

final class HabitToggled extends HabitsAction {
  const HabitToggled({required this.id, required this.date});

  final String id;
  final DateOnly date;
}

final class HabitDeleted extends HabitsAction {
  const HabitDeleted(this.id);

  final String id;
}

sealed class HabitsState {
  const HabitsState();
}

final class HabitsLoading extends HabitsState {
  const HabitsLoading();
}

final class HabitsLoadFailure extends HabitsState {
  const HabitsLoadFailure(this.failure);

  final AppFailure failure;
}

final class HabitsReady extends HabitsState {
  const HabitsReady({
    required this.habits,
    required this.selectedDate,
    this.isSaving = false,
    this.saveFailure,
    this.validationError,
  });

  final List<Habit> habits;
  final DateOnly selectedDate;
  final bool isSaving;
  final AppFailure? saveFailure;
  final HabitValidationError? validationError;

  Habit? habitById(String id) {
    for (final habit in habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }
}

final class HabitsBloc extends Bloc<HabitsAction, HabitsState> {
  HabitsBloc({
    required this.repository,
    required this.idGenerator,
    required this.daySelectionCubit,
    required this.clock,
  }) : super(const HabitsLoading()) {
    on<HabitsStarted>(_onStarted);
    on<HabitsSelectedDaySynced>(_onSelectedDaySynced);
    on<HabitCreated>(_onCreated);
    on<HabitRenamed>(_onRenamed);
    on<HabitToggled>(_onToggled);
    on<HabitDeleted>(_onDeleted);
    _selectionSubscription = daySelectionCubit.stream.listen(
      _onExternalDaySelection,
    );
  }

  final HabitRepository repository;
  final IdGenerator idGenerator;
  final DaySelectionCubit daySelectionCubit;
  final Clock clock;

  StreamSubscription<DateOnly>? _selectionSubscription;

  @override
  Future<void> close() async {
    await _selectionSubscription?.cancel();
    return super.close();
  }

  DateOnly get _today => DateOnly.today(clock.now());

  Future<void> _onStarted(
    HabitsStarted event,
    Emitter<HabitsState> emit,
  ) async {
    emit(const HabitsLoading());
    final result = await repository.readAll();
    result.fold(
      (failure) => emit(HabitsLoadFailure(failure)),
      (habits) => emit(
        HabitsReady(
          habits: List<Habit>.unmodifiable(habits),
          selectedDate: daySelectionCubit.state,
        ),
      ),
    );
  }

  void _onExternalDaySelection(DateOnly date) {
    add(HabitsSelectedDaySynced(date));
  }

  void _onSelectedDaySynced(
    HabitsSelectedDaySynced event,
    Emitter<HabitsState> emit,
  ) {
    final current = state;
    if (current is! HabitsReady || current.selectedDate == event.date) {
      return;
    }
    emit(
      HabitsReady(
        habits: current.habits,
        selectedDate: event.date,
        isSaving: current.isSaving,
        saveFailure: current.saveFailure,
        validationError: current.validationError,
      ),
    );
  }

  Future<void> _onCreated(
    HabitCreated event,
    Emitter<HabitsState> emit,
  ) async {
    final current = state;
    if (current is! HabitsReady) {
      return;
    }
    final error = validateHabitTitle(event.title, current.habits);
    if (error != null) {
      emit(
        HabitsReady(
          habits: current.habits,
          selectedDate: current.selectedDate,
          validationError: error,
        ),
      );
      return;
    }

    final habit = Habit(
      id: idGenerator.next(),
      title: event.title.trim(),
      createdAt: _today,
      completions: const <DateOnly>{},
    );
    final updated = <Habit>[...current.habits, habit];
    emit(
      HabitsReady(
        habits: List<Habit>.unmodifiable(updated),
        selectedDate: current.selectedDate,
        isSaving: true,
      ),
    );
    await _save(current, updated, emit);
  }

  Future<void> _onRenamed(
    HabitRenamed event,
    Emitter<HabitsState> emit,
  ) async {
    final current = state;
    if (current is! HabitsReady) {
      return;
    }
    final index = current.habits.indexWhere((habit) => habit.id == event.id);
    if (index < 0) {
      return;
    }
    final error = validateHabitTitle(
      event.title,
      current.habits,
      ignoreId: event.id,
    );
    if (error != null) {
      emit(
        HabitsReady(
          habits: current.habits,
          selectedDate: current.selectedDate,
          validationError: error,
        ),
      );
      return;
    }

    final updated = <Habit>[...current.habits];
    updated[index] = updated[index].rename(event.title);
    emit(
      HabitsReady(
        habits: List<Habit>.unmodifiable(updated),
        selectedDate: current.selectedDate,
        isSaving: true,
      ),
    );
    await _save(current, updated, emit);
  }

  Future<void> _onToggled(
    HabitToggled event,
    Emitter<HabitsState> emit,
  ) async {
    final current = state;
    if (current is! HabitsReady) {
      return;
    }
    if (event.date.isAfter(_today)) {
      return;
    }
    final index = current.habits.indexWhere((habit) => habit.id == event.id);
    if (index < 0) {
      return;
    }

    final updated = <Habit>[...current.habits];
    updated[index] = updated[index].toggle(event.date);
    emit(
      HabitsReady(
        habits: List<Habit>.unmodifiable(updated),
        selectedDate: current.selectedDate,
        isSaving: true,
      ),
    );
    await _save(current, updated, emit);
  }

  Future<void> _onDeleted(
    HabitDeleted event,
    Emitter<HabitsState> emit,
  ) async {
    final current = state;
    if (current is! HabitsReady) {
      return;
    }
    final updated = current.habits
        .where((habit) => habit.id != event.id)
        .toList();
    if (updated.length == current.habits.length) {
      return;
    }

    emit(
      HabitsReady(
        habits: List<Habit>.unmodifiable(updated),
        selectedDate: current.selectedDate,
        isSaving: true,
      ),
    );
    await _save(current, updated, emit);
  }

  Future<void> _save(
    HabitsReady previous,
    List<Habit> updated,
    Emitter<HabitsState> emit,
  ) async {
    final result = await repository.saveAll(updated);
    result.fold(
      (failure) => emit(
        HabitsReady(
          habits: List<Habit>.unmodifiable(updated),
          selectedDate: previous.selectedDate,
          saveFailure: failure,
        ),
      ),
      (_) => emit(
        HabitsReady(
          habits: List<Habit>.unmodifiable(updated),
          selectedDate: previous.selectedDate,
        ),
      ),
    );
  }
}
