import 'dart:async';

import 'package:day_board/core/settings/theme_mode_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps the selected theme mode and saves changes in the background.
final class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._repository) : super(ThemeMode.system);

  final ThemeModeRepository _repository;

  Future<void> load() async {
    final mode = await _repository.read();
    if (!isClosed) {
      emit(mode);
    }
  }

  void setMode(ThemeMode mode) {
    if (state == mode) {
      return;
    }
    emit(mode);
    unawaited(_repository.write(mode));
  }

  void toggle(Brightness currentBrightness) {
    setMode(
      currentBrightness == Brightness.dark ? ThemeMode.light : ThemeMode.dark,
    );
  }
}
