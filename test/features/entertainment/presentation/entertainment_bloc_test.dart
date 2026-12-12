import 'dart:math';

import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/domain/zodiac_sign.dart';
import 'package:day_board/features/entertainment/domain/entertainment_snapshot.dart';
import 'package:day_board/features/entertainment/domain/horoscope.dart';
import 'package:day_board/features/entertainment/presentation/entertainment_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_entertainment_repositories.dart';
import '../../../helpers/fake_horoscope_source.dart';
import '../../../helpers/fixed_clock.dart';

void main() {
  final clock = FixedClock(DateTime.utc(2026, 12, 11, 10));

  EntertainmentBloc createBloc({
    FakeHoroscopeSource? source,
    FakeHoroscopeCache? cache,
    FakeEntertainmentRepository? repository,
  }) {
    return EntertainmentBloc(
      horoscopeClient: source ?? FakeHoroscopeSource(),
      horoscopeCache: cache ?? FakeHoroscopeCache(),
      repository: repository ?? FakeEntertainmentRepository(),
      clock: clock,
      initialLanguage: 'ru',
      random: Random(42),
    );
  }

  Future<EntertainmentReady> startWithSign(
    EntertainmentBloc bloc, {
    ZodiacSign sign = ZodiacSign.sagittarius,
  }) async {
    bloc.add(const EntertainmentStarted());
    bloc.add(EntertainmentSignChanged(sign));
    final state = await bloc.stream.firstWhere(
      (state) =>
          state is EntertainmentReady &&
          state.sign == sign &&
          state.horoscope is HoroscopeLoaded,
    );
    return state as EntertainmentReady;
  }

  test('loads a horoscope for the sign and today', () async {
    final source = FakeHoroscopeSource();
    final cache = FakeHoroscopeCache();
    final bloc = createBloc(source: source, cache: cache);

    final state = await startWithSign(bloc);

    expect(source.calls, 1);
    expect(source.lastSign, ZodiacSign.sagittarius);
    expect(source.lastDate, DateOnly(2026, 12, 11));
    expect(source.lastLanguage, 'ru');
    final horoscope = (state.horoscope as HoroscopeLoaded).horoscope;
    expect(horoscope.prediction, 'Prediction');
    await Future<void>.delayed(Duration.zero);
    expect(cache.writeCalls, 1);
  });

  test('uses the horoscope cache without a request', () async {
    final cache = FakeHoroscopeCache();
    final source = FakeHoroscopeSource();
    final warm = createBloc(source: source, cache: cache);
    await startWithSign(warm);
    await Future<void>.delayed(Duration.zero);

    final source2 = FakeHoroscopeSource();
    final bloc = createBloc(source: source2, cache: cache);
    final state = await startWithSign(bloc);

    expect(source2.calls, 0);
    expect(state.horoscope, isA<HoroscopeLoaded>());
  });

  test('shows a horoscope failure while keeping local entertainment', () async {
    final source = FakeHoroscopeSource()..failure = const NetworkFailure();
    final bloc = createBloc(source: source);

    bloc.add(const EntertainmentStarted());
    bloc.add(const EntertainmentSignChanged(ZodiacSign.sagittarius));

    final state = await bloc.stream.firstWhere(
      (state) =>
          state is EntertainmentReady && state.horoscope is HoroscopeFailure,
    ) as EntertainmentReady;

    expect(state.horoscope, isA<HoroscopeFailure>());
    expect(state.tarot, isNull);
    expect(state.dice, isNull);
  });

  test('draws one tarot card and ignores a second draw', () async {
    final repository = FakeEntertainmentRepository();
    final bloc = createBloc(repository: repository);
    await startWithSign(bloc);

    bloc.add(const TarotDrawRequested());
    final state = await bloc.stream.firstWhere(
      (state) => state is EntertainmentReady && state.tarot != null,
    ) as EntertainmentReady;
    final firstCard = state.tarot!.cardId;
    expect(repository.saveCalls, 1);

    bloc.add(const TarotDrawRequested());
    await Future<void>.delayed(Duration.zero);

    final latest = bloc.state as EntertainmentReady;
    expect(latest.tarot?.cardId, firstCard);
    expect(repository.saveCalls, 1);
  });

  test('rolls one dice value and ignores a second roll', () async {
    final repository = FakeEntertainmentRepository();
    final bloc = createBloc(repository: repository);
    await startWithSign(bloc);

    bloc.add(const DiceRollRequested());
    final state = await bloc.stream.firstWhere(
      (state) => state is EntertainmentReady && state.dice != null,
    ) as EntertainmentReady;
    expect(state.dice!.value, inInclusiveRange(1, 6));
    expect(repository.saveCalls, 1);

    bloc.add(const DiceRollRequested());
    await Future<void>.delayed(Duration.zero);

    final latest = bloc.state as EntertainmentReady;
    expect(latest.dice?.value, state.dice!.value);
    expect(repository.saveCalls, 1);
  });

  test('restores today tarot and dice after a reload', () async {
    final repository = FakeEntertainmentRepository();
    final cache = FakeHoroscopeCache();
    final first = createBloc(cache: cache, repository: repository);
    await startWithSign(first);
    first.add(const TarotDrawRequested());
    first.add(const DiceRollRequested());
    await first.stream.firstWhere(
      (state) =>
          state is EntertainmentReady &&
          state.tarot != null &&
          state.dice != null,
    );

    final second = createBloc(cache: cache, repository: repository);
    final state = await startWithSign(second);

    expect(state.tarot?.date, DateOnly(2026, 12, 11));
    expect(state.dice?.date, DateOnly(2026, 12, 11));
  });

  test('ignores stored entertainment from another day', () async {
    final repository = FakeEntertainmentRepository(
      snapshot: EntertainmentSnapshot(
        tarot: TarotDraw(
          date: DateOnly(2026, 12, 10),
          cardId: 'major-0',
          drawnAt: DateTime.utc(2026, 12, 10, 10),
        ),
        dice: DiceRoll(
          date: DateOnly(2026, 12, 10),
          value: 6,
          rolledAt: DateTime.utc(2026, 12, 10, 10),
        ),
      ),
    );
    final bloc = createBloc(repository: repository);

    final state = await startWithSign(bloc);

    expect(state.tarot, isNull);
    expect(state.dice, isNull);
  });

  test('changes language and reloads the horoscope', () async {
    final source = FakeHoroscopeSource();
    final bloc = createBloc(source: source);
    await startWithSign(bloc);

    bloc.add(const EntertainmentLocaleChanged('en'));

    final state = await bloc.stream.firstWhere(
      (state) =>
          state is EntertainmentReady &&
          state.horoscope is HoroscopeLoaded &&
          (state.horoscope as HoroscopeLoaded).horoscope.language == 'en',
    ) as EntertainmentReady;

    expect(source.lastLanguage, 'en');
    expect(source.calls, 2);
    expect(state.sign, ZodiacSign.sagittarius);
  });

  test('reloads the horoscope when the sign changes', () async {
    final source = FakeHoroscopeSource();
    final bloc = createBloc(source: source);
    await startWithSign(bloc);

    bloc.add(const EntertainmentSignChanged(ZodiacSign.leo));

    final state = await bloc.stream.firstWhere(
      (state) =>
          state is EntertainmentReady &&
          state.sign == ZodiacSign.leo &&
          state.horoscope is HoroscopeLoaded,
    ) as EntertainmentReady;

    expect(source.lastSign, ZodiacSign.leo);
    expect(source.calls, 2);
    expect(state.sign, ZodiacSign.leo);
  });

  test('does not cache an English translation fallback', () async {
    final source = FakeHoroscopeSource(
      horoscope: Horoscope(
        sign: ZodiacSign.sagittarius,
        date: DateOnly(2026, 12, 11),
        language: 'ru',
        prediction: 'English prediction',
        fetchedAt: DateTime.utc(2026, 12, 11, 10),
        translationFallback: true,
      ),
    );
    final cache = FakeHoroscopeCache();
    final bloc = createBloc(source: source, cache: cache);

    await startWithSign(bloc);
    await Future<void>.delayed(Duration.zero);

    expect(cache.writeCalls, 0);
  });

  test('ignores a cached translation fallback and retries', () async {
    final fallback = Horoscope(
      sign: ZodiacSign.sagittarius,
      date: DateOnly(2026, 12, 11),
      language: 'ru',
      prediction: 'English prediction',
      fetchedAt: DateTime.utc(2026, 12, 11, 10),
      translationFallback: true,
    );
    final cache = FakeHoroscopeCache(
      entries: <String, Horoscope>{'sagittarius|2026-12-11|ru': fallback},
    );
    final source = FakeHoroscopeSource();
    final bloc = createBloc(source: source, cache: cache);

    final state = await startWithSign(bloc);

    expect(source.calls, 1);
    final horoscope = (state.horoscope as HoroscopeLoaded).horoscope;
    expect(horoscope.translationFallback, isFalse);
  });
}
