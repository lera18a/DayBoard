import 'dart:async';
import 'dart:math';

import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/domain/zodiac_sign.dart';
import 'package:day_board/core/utils/clock.dart';
import 'package:day_board/features/entertainment/data/local_horoscope_cache.dart';
import 'package:day_board/features/entertainment/domain/entertainment_repository.dart';
import 'package:day_board/features/entertainment/domain/entertainment_snapshot.dart';
import 'package:day_board/features/entertainment/domain/horoscope.dart';
import 'package:day_board/features/entertainment/domain/horoscope_source.dart';
import 'package:day_board/features/entertainment/domain/tarot_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

sealed class EntertainmentEvent {
  const EntertainmentEvent();
}

final class EntertainmentStarted extends EntertainmentEvent {
  const EntertainmentStarted();
}

final class EntertainmentSignChanged extends EntertainmentEvent {
  const EntertainmentSignChanged(this.sign);

  final ZodiacSign sign;
}

final class EntertainmentLocaleChanged extends EntertainmentEvent {
  const EntertainmentLocaleChanged(this.language);

  final String language;
}

final class HoroscopeRetryRequested extends EntertainmentEvent {
  const HoroscopeRetryRequested();
}

final class TarotDrawRequested extends EntertainmentEvent {
  const TarotDrawRequested();
}

final class DiceRollRequested extends EntertainmentEvent {
  const DiceRollRequested();
}

sealed class EntertainmentState {
  const EntertainmentState();
}

final class EntertainmentLoading extends EntertainmentState {
  const EntertainmentLoading();
}

sealed class HoroscopeState {
  const HoroscopeState();
}

final class HoroscopeLoading extends HoroscopeState {
  const HoroscopeLoading();
}

final class HoroscopeFailure extends HoroscopeState {
  const HoroscopeFailure(this.failure);

  final AppFailure failure;
}

final class HoroscopeLoaded extends HoroscopeState {
  const HoroscopeLoaded(this.horoscope);

  final Horoscope horoscope;
}

final class EntertainmentReady extends EntertainmentState {
  const EntertainmentReady({
    required this.date,
    required this.sign,
    required this.horoscope,
    required this.tarot,
    required this.dice,
    this.isSaving = false,
    this.saveFailure,
  });

  final DateOnly date;
  final ZodiacSign? sign;
  final HoroscopeState horoscope;
  final TarotDraw? tarot;
  final DiceRoll? dice;
  final bool isSaving;
  final AppFailure? saveFailure;

  EntertainmentReady copyWith({
    DateOnly? date,
    ZodiacSign? sign,
    HoroscopeState? horoscope,
    TarotDraw? tarot,
    DiceRoll? dice,
    bool? isSaving,
    AppFailure? saveFailure,
    bool clearSaveFailure = false,
  }) {
    return EntertainmentReady(
      date: date ?? this.date,
      sign: sign ?? this.sign,
      horoscope: horoscope ?? this.horoscope,
      tarot: tarot ?? this.tarot,
      dice: dice ?? this.dice,
      isSaving: isSaving ?? this.isSaving,
      saveFailure: clearSaveFailure ? null : (saveFailure ?? this.saveFailure),
    );
  }
}

final class EntertainmentBloc
    extends Bloc<EntertainmentEvent, EntertainmentState> {
  EntertainmentBloc({
    required this.horoscopeClient,
    required this.horoscopeCache,
    required this.repository,
    required this.clock,
    required String initialLanguage,
    Random? random,
  }) : _language = initialLanguage,
       _random = random ?? Random(),
       super(const EntertainmentLoading()) {
    on<EntertainmentStarted>(_onStarted);
    on<EntertainmentSignChanged>(_onSignChanged);
    on<EntertainmentLocaleChanged>(_onLocaleChanged);
    on<HoroscopeRetryRequested>(_onHoroscopeRetry);
    on<TarotDrawRequested>(_onTarotDraw);
    on<DiceRollRequested>(_onDiceRoll);
  }

  final HoroscopeSource horoscopeClient;
  final HoroscopeCacheRepository horoscopeCache;
  final EntertainmentRepository repository;
  final Clock clock;
  final Random _random;

  String _language;
  ZodiacSign? _sign;
  EntertainmentSnapshot _snapshot = const EntertainmentSnapshot();
  final Map<String, Future<Either<AppFailure, Horoscope>>> _inFlight =
      <String, Future<Either<AppFailure, Horoscope>>>{};

  DateOnly get _today => DateOnly.today(clock.now());

  Future<void> _onStarted(
    EntertainmentStarted event,
    Emitter<EntertainmentState> emit,
  ) async {
    final result = await repository.read();
    _snapshot = result.getOrElse((_) => const EntertainmentSnapshot());
    final today = _today;
    _snapshot = EntertainmentSnapshot(
      tarot: _snapshot.tarot?.date == today ? _snapshot.tarot : null,
      dice: _snapshot.dice?.date == today ? _snapshot.dice : null,
    );
    emit(
      EntertainmentReady(
        date: today,
        sign: _sign,
        horoscope: const HoroscopeLoading(),
        tarot: _snapshot.tarot,
        dice: _snapshot.dice,
      ),
    );
    if (_sign != null) {
      await _loadHoroscope(emit);
    }
  }

  Future<void> _onSignChanged(
    EntertainmentSignChanged event,
    Emitter<EntertainmentState> emit,
  ) async {
    if (_sign == event.sign) {
      return;
    }
    _sign = event.sign;
    final current = state;
    if (current is EntertainmentReady) {
      emit(
        current.copyWith(
          sign: _sign,
          horoscope: const HoroscopeLoading(),
          date: _today,
          clearSaveFailure: true,
        ),
      );
    } else {
      emit(
        EntertainmentReady(
          date: _today,
          sign: _sign,
          horoscope: const HoroscopeLoading(),
          tarot: _snapshot.tarot,
          dice: _snapshot.dice,
        ),
      );
    }
    await _loadHoroscope(emit);
  }

  Future<void> _onLocaleChanged(
    EntertainmentLocaleChanged event,
    Emitter<EntertainmentState> emit,
  ) async {
    if (_language == event.language) {
      return;
    }
    _language = event.language;
    if (_sign == null) {
      return;
    }
    final current = state;
    if (current is EntertainmentReady) {
      emit(current.copyWith(horoscope: const HoroscopeLoading()));
      await _loadHoroscope(emit);
    }
  }

  Future<void> _onHoroscopeRetry(
    HoroscopeRetryRequested event,
    Emitter<EntertainmentState> emit,
  ) async {
    if (_sign == null) {
      return;
    }
    final current = state;
    if (current is EntertainmentReady) {
      emit(current.copyWith(horoscope: const HoroscopeLoading()));
    }
    await _loadHoroscope(emit, skipCache: true);
  }

  Future<void> _loadHoroscope(
    Emitter<EntertainmentState> emit, {
    bool skipCache = false,
  }) async {
    final sign = _sign;
    if (sign == null) {
      return;
    }
    final date = _today;
    final language = _language;

    if (!skipCache) {
      final cached = await horoscopeCache.read(
        sign: sign,
        date: date,
        language: language,
      );
      final value = cached.getOrElse((_) => null);
      if (value != null && !value.translationFallback) {
        emit(_withHoroscope(HoroscopeLoaded(value)));
        return;
      }
    }

    emit(_withHoroscope(const HoroscopeLoading()));
    final key = LocalHoroscopeCache.keyFor(
      sign: sign,
      date: date,
      language: language,
    );
    final future = _inFlight.putIfAbsent(
      key,
      () => horoscopeClient.fetch(
        sign: sign,
        date: date,
        language: language,
        now: clock.now(),
      ),
    );

    final result = await future;
    _inFlight.remove(key);
    if (_sign != sign || _today != date || _language != language) {
      return;
    }
    result.fold((failure) => emit(_withHoroscope(HoroscopeFailure(failure))), (
      horoscope,
    ) {
      if (!horoscope.translationFallback) {
        unawaited(horoscopeCache.write(horoscope));
      }
      emit(_withHoroscope(HoroscopeLoaded(horoscope)));
    });
  }

  EntertainmentReady _withHoroscope(HoroscopeState horoscope) {
    final current = state;
    if (current is EntertainmentReady) {
      return current.copyWith(horoscope: horoscope, sign: _sign, date: _today);
    }
    return EntertainmentReady(
      date: _today,
      sign: _sign,
      horoscope: horoscope,
      tarot: _snapshot.tarot,
      dice: _snapshot.dice,
    );
  }

  Future<void> _onTarotDraw(
    TarotDrawRequested event,
    Emitter<EntertainmentState> emit,
  ) async {
    final current = state;
    if (current is! EntertainmentReady || current.tarot != null) {
      return;
    }
    final card = TarotDeck.cards[_random.nextInt(TarotDeck.cards.length)];
    final draw = TarotDraw(
      date: _today,
      cardId: card.id,
      drawnAt: clock.now().toUtc(),
    );
    _snapshot = _snapshot.copyWith(tarot: draw);
    emit(current.copyWith(tarot: draw, isSaving: true));
    await _save(emit);
  }

  Future<void> _onDiceRoll(
    DiceRollRequested event,
    Emitter<EntertainmentState> emit,
  ) async {
    final current = state;
    if (current is! EntertainmentReady || current.dice != null) {
      return;
    }
    final value = _random.nextInt(6) + 1;
    final roll = DiceRoll(
      date: _today,
      value: value,
      rolledAt: clock.now().toUtc(),
    );
    _snapshot = _snapshot.copyWith(dice: roll);
    emit(current.copyWith(dice: roll, isSaving: true));
    await _save(emit);
  }

  Future<void> _save(Emitter<EntertainmentState> emit) async {
    final result = await repository.save(_snapshot);
    result.fold(
      (failure) {
        final current = state;
        if (current is EntertainmentReady) {
          emit(current.copyWith(isSaving: false, saveFailure: failure));
        }
      },
      (_) {
        final current = state;
        if (current is EntertainmentReady) {
          emit(current.copyWith(isSaving: false, clearSaveFailure: true));
        }
      },
    );
  }
}
