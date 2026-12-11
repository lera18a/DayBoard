import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/utils/clock.dart';
import 'package:day_board/features/profile/domain/interest.dart';
import 'package:day_board/features/profile/domain/profile_repository.dart';
import 'package:day_board/features/profile/domain/profile_validation.dart';
import 'package:day_board/features/profile/domain/user_profile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class ProfileEvent {
  const ProfileEvent();
}

final class ProfileStarted extends ProfileEvent {
  const ProfileStarted();
}

final class ProfileOnboardingSubmitted extends ProfileEvent {
  const ProfileOnboardingSubmitted({
    required this.name,
    required this.birthDate,
    required this.interests,
  });

  final String name;
  final DateOnly? birthDate;
  final Set<Interest> interests;
}

final class ProfileNameChanged extends ProfileEvent {
  const ProfileNameChanged(this.name);

  final String name;
}

final class ProfileBirthDateChanged extends ProfileEvent {
  const ProfileBirthDateChanged(this.birthDate);

  final DateOnly birthDate;
}

final class ProfileInterestToggled extends ProfileEvent {
  const ProfileInterestToggled(this.interest);

  final Interest interest;
}

final class ProfileResetRequested extends ProfileEvent {
  const ProfileResetRequested();
}

sealed class ProfileState {
  const ProfileState();
}

final class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

final class ProfileLoadFailure extends ProfileState {
  const ProfileLoadFailure(this.failure);

  final AppFailure failure;
}

final class ProfileLoaded extends ProfileState {
  const ProfileLoaded({
    required this.profile,
    required this.nameDraft,
    required this.interestsDraft,
    required this.birthDateDraft,
    required this.birthDateError,
    required this.nameError,
    required this.isSaving,
    required this.saveFailure,
    required this.today,
  });

  final UserProfile? profile;
  final String nameDraft;
  final Set<Interest> interestsDraft;
  final DateOnly? birthDateDraft;
  final BirthDateValidationError? birthDateError;
  final NameValidationError? nameError;
  final bool isSaving;
  final AppFailure? saveFailure;
  final DateOnly today;

  bool get needsOnboarding => profile == null;
}

final class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc({required this.repository, required this.clock})
      : super(const ProfileLoading()) {
    on<ProfileStarted>(_onStarted);
    on<ProfileOnboardingSubmitted>(_onOnboardingSubmitted);
    on<ProfileNameChanged>(_onNameChanged);
    on<ProfileBirthDateChanged>(_onBirthDateChanged);
    on<ProfileInterestToggled>(_onInterestToggled);
    on<ProfileResetRequested>(_onResetRequested);
  }

  final ProfileRepository repository;
  final Clock clock;

  DateOnly get _today => DateOnly.today(clock.now());

  ProfileLoaded _loaded({
    UserProfile? profile,
    String? nameDraft,
    Set<Interest>? interestsDraft,
    DateOnly? birthDateDraft,
    BirthDateValidationError? birthDateError,
    NameValidationError? nameError,
    bool isSaving = false,
    AppFailure? saveFailure,
  }) {
    return ProfileLoaded(
      profile: profile,
      nameDraft: nameDraft ?? profile?.name ?? '',
      interestsDraft: Set<Interest>.unmodifiable(
        interestsDraft ?? profile?.interests ?? Interest.defaults,
      ),
      birthDateDraft: birthDateDraft ?? profile?.birthDate,
      birthDateError: birthDateError,
      nameError: nameError,
      isSaving: isSaving,
      saveFailure: saveFailure,
      today: _today,
    );
  }

  Future<void> _onStarted(
    ProfileStarted event,
    Emitter<ProfileState> emit,
  ) async {
    emit(const ProfileLoading());
    final result = await repository.read();
    result.fold(
      (failure) => emit(ProfileLoadFailure(failure)),
      (profile) => emit(_loaded(profile: profile)),
    );
  }

  Future<void> _onOnboardingSubmitted(
    ProfileOnboardingSubmitted event,
    Emitter<ProfileState> emit,
  ) async {
    final nameError = ProfileValidation.validateName(event.name);
    final birthDateError = ProfileValidation.validateBirthDate(
      event.birthDate,
      _today,
    );
    if (nameError != null || birthDateError != null) {
      emit(
        _loaded(
          nameDraft: event.name,
          interestsDraft: event.interests,
          birthDateDraft: event.birthDate,
          nameError: nameError,
          birthDateError: birthDateError,
        ),
      );
      return;
    }

    final profile = UserProfile(
      name: event.name.trim(),
      birthDate: event.birthDate!,
      interests: event.interests,
    );

    emit(
      _loaded(
        nameDraft: event.name,
        interestsDraft: event.interests,
        birthDateDraft: event.birthDate,
        isSaving: true,
      ),
    );
    final result = await repository.save(profile);
    result.fold(
      (failure) => emit(
        _loaded(
          nameDraft: event.name,
          interestsDraft: event.interests,
          birthDateDraft: event.birthDate,
          saveFailure: failure,
        ),
      ),
      (_) => emit(_loaded(profile: profile)),
    );
  }

  Future<void> _onNameChanged(
    ProfileNameChanged event,
    Emitter<ProfileState> emit,
  ) async {
    final current = state;
    if (current is! ProfileLoaded) {
      return;
    }

    final nameError = ProfileValidation.validateName(event.name);
    if (nameError != null) {
      emit(
        _loaded(
          profile: current.profile,
          nameDraft: event.name,
          interestsDraft: current.interestsDraft,
          birthDateDraft: current.birthDateDraft,
          nameError: nameError,
        ),
      );
      return;
    }

    if (current.profile == null) {
      emit(
        _loaded(
          nameDraft: event.name,
          interestsDraft: current.interestsDraft,
          birthDateDraft: current.birthDateDraft,
        ),
      );
      return;
    }

    final updated = current.profile!.copyWith(name: event.name.trim());
    emit(
      _loaded(
        profile: updated,
        nameDraft: event.name,
        isSaving: true,
      ),
    );
    final result = await repository.save(updated);
    result.fold(
      (failure) => emit(
        _loaded(
          profile: updated,
          nameDraft: event.name,
          saveFailure: failure,
        ),
      ),
      (_) => emit(_loaded(profile: updated, nameDraft: event.name)),
    );
  }

  Future<void> _onBirthDateChanged(
    ProfileBirthDateChanged event,
    Emitter<ProfileState> emit,
  ) async {
    final current = state;
    if (current is! ProfileLoaded) {
      return;
    }

    final birthDateError = ProfileValidation.validateBirthDate(
      event.birthDate,
      _today,
    );
    if (birthDateError != null) {
      emit(
        _loaded(
          profile: current.profile,
          nameDraft: current.nameDraft,
          interestsDraft: current.interestsDraft,
          birthDateDraft: current.birthDateDraft,
          birthDateError: birthDateError,
        ),
      );
      return;
    }

    if (current.profile == null) {
      emit(
        _loaded(
          nameDraft: current.nameDraft,
          interestsDraft: current.interestsDraft,
          birthDateDraft: event.birthDate,
        ),
      );
      return;
    }

    final updated = current.profile!.copyWith(birthDate: event.birthDate);
    emit(
      _loaded(
        profile: updated,
        nameDraft: current.nameDraft,
        birthDateDraft: event.birthDate,
        isSaving: true,
      ),
    );
    final result = await repository.save(updated);
    result.fold(
      (failure) => emit(
        _loaded(
          profile: updated,
          nameDraft: current.nameDraft,
          birthDateDraft: event.birthDate,
          saveFailure: failure,
        ),
      ),
      (_) => emit(
        _loaded(
          profile: updated,
          nameDraft: current.nameDraft,
          birthDateDraft: event.birthDate,
        ),
      ),
    );
  }

  Future<void> _onInterestToggled(
    ProfileInterestToggled event,
    Emitter<ProfileState> emit,
  ) async {
    final current = state;
    if (current is! ProfileLoaded) {
      return;
    }

    final draft = <Interest>{...current.interestsDraft};
    if (!draft.remove(event.interest)) {
      draft.add(event.interest);
    }

    if (current.profile == null) {
      emit(
        _loaded(
          nameDraft: current.nameDraft,
          interestsDraft: draft,
          birthDateDraft: current.birthDateDraft,
        ),
      );
      return;
    }

    final updated = current.profile!.copyWith(
      interests: Set<Interest>.unmodifiable(draft),
    );
    emit(
      _loaded(
        profile: updated,
        nameDraft: current.nameDraft,
        interestsDraft: draft,
        isSaving: true,
      ),
    );
    final result = await repository.save(updated);
    result.fold(
      (failure) => emit(
        _loaded(
          profile: updated,
          nameDraft: current.nameDraft,
          interestsDraft: draft,
          saveFailure: failure,
        ),
      ),
      (_) => emit(
        _loaded(
          profile: updated,
          nameDraft: current.nameDraft,
          interestsDraft: draft,
        ),
      ),
    );
  }

  Future<void> _onResetRequested(
    ProfileResetRequested event,
    Emitter<ProfileState> emit,
  ) async {
    final current = state;
    if (current is! ProfileLoaded || current.profile == null) {
      return;
    }

    emit(
      _loaded(
        profile: current.profile,
        nameDraft: current.nameDraft,
        interestsDraft: current.interestsDraft,
        birthDateDraft: current.birthDateDraft,
        isSaving: true,
      ),
    );
    final result = await repository.clear();
    result.fold(
      (failure) => emit(
        _loaded(
          profile: current.profile,
          nameDraft: current.nameDraft,
          interestsDraft: current.interestsDraft,
          birthDateDraft: current.birthDateDraft,
          saveFailure: failure,
        ),
      ),
      (_) => emit(_loaded()),
    );
  }
}
