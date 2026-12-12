import 'dart:async';

import 'package:day_board/core/settings/locale_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps the selected interface locale and saves changes in the background.
final class LocaleCubit extends Cubit<Locale> {
  LocaleCubit(
    this._repository, {
    Locale initial = const Locale('ru'),
  }) : super(initial);

  final LocaleRepository _repository;

  Future<void> load() async {
    final saved = await _repository.read();
    if (isClosed || saved == null) {
      return;
    }
    emit(Locale(saved));
  }

  void setLanguage(String languageCode) {
    if (languageCode != 'ru' && languageCode != 'en') {
      return;
    }
    final next = Locale(languageCode);
    if (state == next) {
      return;
    }
    emit(next);
    unawaited(_repository.write(languageCode));
  }
}
