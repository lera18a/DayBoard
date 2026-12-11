import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/shared/day_selection/selected_day_repository.dart';
import 'package:day_board/core/utils/clock.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Single source of truth for the selected calendar day.
final class DaySelectionCubit extends Cubit<DateOnly> {
  DaySelectionCubit({
    required this.repository,
    required Clock clock,
  }) : super(DateOnly.today(clock.now()));

  final SelectedDayRepository repository;

  Future<void> load() async {
    final result = await repository.read();
    result.fold((failure) {
      // A missing selected day is not fatal; today stays selected.
    }, (date) {
      if (date != null) {
        emit(date);
      }
    });
  }

  Future<void> select(DateOnly date) async {
    if (date == state) {
      return;
    }
    emit(date);
    await repository.save(date);
  }
}
