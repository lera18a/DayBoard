import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/features/profile/domain/interest.dart';
import 'package:day_board/features/profile/domain/profile_validation.dart';
import 'package:day_board/features/profile/domain/user_profile.dart';
import 'package:day_board/features/profile/presentation/profile_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_profile_repository.dart';
import '../../../helpers/fixed_clock.dart';

void main() {
  final clock = FixedClock(DateTime(2026, 12, 11, 10));

  ProfileBloc createBloc(FakeProfileRepository repository) {
    return ProfileBloc(repository: repository, clock: clock);
  }

  Future<ProfileLoaded> waitFor(
    ProfileBloc bloc,
    bool Function(ProfileLoaded state) predicate,
  ) async {
    final state = await bloc.stream.firstWhere(
      (state) => state is ProfileLoaded && predicate(state),
    );
    return state as ProfileLoaded;
  }

  Future<ProfileLoaded> startAndWait(ProfileBloc bloc) async {
    bloc.add(const ProfileStarted());
    return waitFor(bloc, (_) => true);
  }

  test('loads a missing profile into onboarding defaults', () async {
    final repository = FakeProfileRepository();
    final bloc = createBloc(repository);

    final state = await startAndWait(bloc);

    expect(state.needsOnboarding, isTrue);
    expect(state.interestsDraft, Interest.defaults);
    expect(state.birthDateDraft, isNull);
    expect(repository.readCalls, 1);
  });

  test('loads a saved profile and calculates drafts', () async {
    final repository = FakeProfileRepository(
      storedProfile: UserProfile(
        name: 'Анна',
        birthDate: DateOnly(1996, 12, 11),
        interests: <Interest>{Interest.technology},
      ),
    );
    final bloc = createBloc(repository);

    final state = await startAndWait(bloc);

    expect(state.needsOnboarding, isFalse);
    expect(state.profile?.name, 'Анна');
    expect(state.nameDraft, 'Анна');
    expect(state.birthDateDraft, DateOnly(1996, 12, 11));
    expect(state.today, DateOnly(2026, 12, 11));
  });

  test('reports a load failure', () async {
    final repository = FakeProfileRepository()
      ..readFailure = const StorageFailure();
    final bloc = createBloc(repository);

    bloc.add(const ProfileStarted());

    final state = await bloc.stream.firstWhere(
      (state) => state is ProfileLoadFailure,
    );
    expect((state as ProfileLoadFailure).failure, isA<StorageFailure>());
  });

  test('saves the onboarding profile in one step', () async {
    final repository = FakeProfileRepository();
    final bloc = createBloc(repository);
    await startAndWait(bloc);

    bloc.add(
      ProfileOnboardingSubmitted(
        name: ' Анна ',
        birthDate: DateOnly(1996, 12, 11),
        interests: <Interest>{Interest.science, Interest.food},
      ),
    );

    final state = await waitFor(bloc, (state) => state.profile != null);

    expect(state.profile?.name, 'Анна');
    expect(state.profile?.birthDate, DateOnly(1996, 12, 11));
    expect(repository.storedProfile, state.profile);
    expect(repository.saveCalls, 1);
  });

  test('rejects onboarding without a birth date', () async {
    final repository = FakeProfileRepository();
    final bloc = createBloc(repository);
    await startAndWait(bloc);

    bloc.add(
      ProfileOnboardingSubmitted(
        name: 'Анна',
        birthDate: null,
        interests: <Interest>{Interest.technology},
      ),
    );

    final state = await waitFor(
      bloc,
      (state) => state.birthDateError == BirthDateValidationError.required,
    );

    expect(state.profile, isNull);
    expect(repository.saveCalls, 0);
  });

  test('rejects a future birth date and a too long name', () async {
    final repository = FakeProfileRepository();
    final bloc = createBloc(repository);
    await startAndWait(bloc);

    bloc.add(
      ProfileOnboardingSubmitted(
        name: 'a' * 61,
        birthDate: DateOnly(2027, 1, 1),
        interests: <Interest>{Interest.technology},
      ),
    );

    final state = await waitFor(
      bloc,
      (state) => state.birthDateError == BirthDateValidationError.future,
    );

    expect(state.nameError, NameValidationError.tooLong);
    expect(repository.saveCalls, 0);
  });

  test('auto-saves a changed name', () async {
    final repository = FakeProfileRepository(
      storedProfile: UserProfile(
        name: 'Анна',
        birthDate: DateOnly(1996, 12, 11),
        interests: <Interest>{Interest.technology},
      ),
    );
    final bloc = createBloc(repository);
    await startAndWait(bloc);

    bloc.add(const ProfileNameChanged('Мария'));

    final state = await waitFor(
      bloc,
      (state) => state.profile?.name == 'Мария' && !state.isSaving,
    );

    expect(state.nameDraft, 'Мария');
    expect(repository.storedProfile?.name, 'Мария');
    expect(repository.saveCalls, 1);
  });

  test('auto-saves a toggled interest', () async {
    final repository = FakeProfileRepository(
      storedProfile: UserProfile(
        name: 'Анна',
        birthDate: DateOnly(1996, 12, 11),
        interests: <Interest>{Interest.technology},
      ),
    );
    final bloc = createBloc(repository);
    await startAndWait(bloc);

    bloc.add(const ProfileInterestToggled(Interest.technology));

    final state = await waitFor(
      bloc,
      (state) => state.profile?.interests.isEmpty ?? false,
    );

    expect(state.interestsDraft, isEmpty);
    expect(repository.storedProfile?.interests, isEmpty);
  });

  test('keeps the previous date when a new date is invalid', () async {
    final previousDate = DateOnly(1996, 12, 11);
    final repository = FakeProfileRepository(
      storedProfile: UserProfile(
        name: 'Анна',
        birthDate: previousDate,
        interests: <Interest>{Interest.technology},
      ),
    );
    final bloc = createBloc(repository);
    await startAndWait(bloc);

    bloc.add(ProfileBirthDateChanged(DateOnly(2027, 1, 1)));

    final state = await waitFor(
      bloc,
      (state) => state.birthDateError == BirthDateValidationError.future,
    );

    expect(state.profile?.birthDate, previousDate);
    expect(state.birthDateDraft, previousDate);
    expect(repository.saveCalls, 0);
  });

  test('resets the profile and returns to onboarding', () async {
    final repository = FakeProfileRepository(
      storedProfile: UserProfile(
        name: 'Анна',
        birthDate: DateOnly(1996, 12, 11),
        interests: <Interest>{Interest.technology},
      ),
    );
    final bloc = createBloc(repository);
    await startAndWait(bloc);

    bloc.add(const ProfileResetRequested());

    final state = await waitFor(bloc, (state) => state.needsOnboarding);

    expect(repository.storedProfile, isNull);
    expect(repository.clearCalls, 1);
    expect(state.profile, isNull);
  });

  test('exposes a save failure without losing the onboarding draft', () async {
    final repository = FakeProfileRepository()
      ..saveFailure = const StorageFailure();
    final bloc = createBloc(repository);
    await startAndWait(bloc);

    bloc.add(
      ProfileOnboardingSubmitted(
        name: 'Анна',
        birthDate: DateOnly(1996, 12, 11),
        interests: <Interest>{Interest.technology},
      ),
    );

    final state = await waitFor(
      bloc,
      (state) => state.saveFailure is StorageFailure,
    );

    expect(state.profile, isNull);
    expect(state.nameDraft, 'Анна');
    expect(state.birthDateDraft, DateOnly(1996, 12, 11));
  });
}
