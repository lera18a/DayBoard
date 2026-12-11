import 'dart:async';

import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/ui/theme/app_colors.dart';
import 'package:day_board/features/profile/domain/interest.dart';
import 'package:day_board/features/profile/domain/profile_validation.dart';
import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/features/profile/presentation/profile_bloc.dart';
import 'package:day_board/features/profile/presentation/profile_l10n.dart';
import 'package:day_board/l10n/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showProfileEditSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => const ProfileEditSheet(),
  );
}

class ProfileEditSheet extends StatefulWidget {
  const ProfileEditSheet({super.key});

  @override
  State<ProfileEditSheet> createState() => _ProfileEditSheetState();
}

class _ProfileEditSheetState extends State<ProfileEditSheet> {
  late final ProfileBloc _bloc;
  late final TextEditingController _nameController;
  Timer? _nameDebounce;
  String _lastSavedName = '';

  @override
  void initState() {
    super.initState();
    _bloc = context.read<ProfileBloc>();
    final state = _bloc.state;
    final profile = state is ProfileLoaded ? state.profile : null;
    _lastSavedName = profile?.name ?? '';
    _nameController = TextEditingController(text: _lastSavedName);
  }

  @override
  void dispose() {
    _nameDebounce?.cancel();
    if (!_bloc.isClosed && _nameController.text.trim() != _lastSavedName) {
      _bloc.add(ProfileNameChanged(_nameController.text));
    }
    _nameController.dispose();
    super.dispose();
  }

  void _onNameChanged(String value) {
    _nameDebounce?.cancel();
    _nameDebounce = Timer(const Duration(milliseconds: 400), () {
      _lastSavedName = value.trim();
      _bloc.add(ProfileNameChanged(value));
    });
  }

  Future<void> _pickDate() async {
    final state = _bloc.state;
    if (state is! ProfileLoaded) {
      return;
    }
    final today = state.today.toDateTime();
    final initial =
        state.profile?.birthDate.toDateTime() ??
        DateTime(today.year - 20, today.month, today.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: today,
    );
    if (picked != null) {
      _bloc.add(ProfileBirthDateChanged(DateOnly.fromDateTime(picked)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        if (state is! ProfileLoaded || state.profile == null) {
          return const SizedBox.shrink();
        }
        final l10n = context.l10n;
        final locale = Localizations.localeOf(context);
        final theme = Theme.of(context);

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
                          l10n.profileEditTitle,
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        tooltip: l10n.actionClose,
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  if (state.saveFailure != null) ...<Widget>[
                    const SizedBox(height: 8),
                    Text(
                      state.saveFailure!.localizedMessage(l10n),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ],
                  if (state.isSaving)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: LinearProgressIndicator(minHeight: 2),
                    ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('profile-name-field'),
                    controller: _nameController,
                    maxLength: ProfileValidation.maxNameLength,
                    onChanged: _onNameChanged,
                    decoration: InputDecoration(
                      labelText: l10n.profileNameLabel,
                      hintText: l10n.profileNameHint,
                      counterText: '',
                      errorText: state.nameError?.message(l10n),
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    key: const Key('profile-date-field'),
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(14),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: l10n.profileBirthDateLabel,
                        errorText: state.birthDateError?.message(l10n),
                      ),
                      child: Row(
                        children: <Widget>[
                          const Icon(
                            Icons.event_outlined,
                            size: 18,
                            color: AppColors.muted,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              state.profile!.birthDate.formatLong(locale),
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l10n.profileInterestsTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.profileInterestsHint,
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: Interest.values
                        .map(
                          (interest) => FilterChip(
                            key: Key('edit-interest-${interest.name}'),
                            label: Text(interest.label(l10n)),
                            selected: state.interestsDraft.contains(interest),
                            onSelected: (_) => _bloc.add(
                              ProfileInterestToggled(interest),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.actionDone),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
