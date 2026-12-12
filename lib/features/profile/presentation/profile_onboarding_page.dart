import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/ui/theme/app_colors.dart';
import 'package:day_board/core/ui/widgets/section_tile.dart';
import 'package:day_board/core/ui/widgets/language_toggle_button.dart';
import 'package:day_board/core/ui/widgets/theme_toggle_button.dart';
import 'package:day_board/core/domain/interest.dart';
import 'package:day_board/features/profile/domain/profile_validation.dart';
import 'package:day_board/features/profile/presentation/profile_bloc.dart';
import 'package:day_board/features/profile/presentation/profile_l10n.dart';
import 'package:day_board/l10n/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class ProfileOnboardingPage extends StatefulWidget {
  const ProfileOnboardingPage({super.key});

  @override
  State<ProfileOnboardingPage> createState() => _ProfileOnboardingPageState();
}

class _ProfileOnboardingPageState extends State<ProfileOnboardingPage> {
  final TextEditingController _nameController = TextEditingController();
  final Set<Interest> _selectedInterests = <Interest>{};
  DateOnly? _selectedDate;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final state = context.read<ProfileBloc>().state;
    final today = state is ProfileLoaded
        ? state.today
        : DateOnly.today(DateTime.now());
    final initial = _selectedDate?.toDateTime() ??
        DateTime(today.year - 20, today.month, today.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: today.toDateTime(),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = DateOnly.fromDateTime(picked);
      });
    }
  }

  void _submit() {
    context.read<ProfileBloc>().add(
      ProfileOnboardingSubmitted(
        name: _nameController.text,
        birthDate: _selectedDate,
        interests: _selectedInterests,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        if (state is! ProfileLoaded) {
          return const SizedBox.shrink();
        }
        final l10n = context.l10n;
        final locale = Localizations.localeOf(context);
        final theme = Theme.of(context);
        final birthDateError = state.birthDateError;

        return Scaffold(
          key: const Key('profile-onboarding'),
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          const SizedBox(width: 48),
                          Expanded(
                            child: Text(
                              l10n.appName,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: theme.colorScheme.primary,
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                          const LanguageToggleButton(),
                          const ThemeToggleButton(),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SectionTile(
                        title: l10n.profileOnboardingTitle,
                        icon: Icons.person_outline,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Text(
                              l10n.profileOnboardingSubtitle,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: context.appColors.muted,
                              ),
                            ),
                            const SizedBox(height: 20),
                            TextField(
                              key: const Key('onboarding-name-field'),
                              controller: _nameController,
                              maxLength: ProfileValidation.maxNameLength,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: l10n.profileNameLabel,
                                hintText: l10n.profileNameHint,
                                helperText: l10n.profileNameOptional,
                                counterText: '',
                                errorText: state.nameError?.message(l10n),
                              ),
                            ),
                            const SizedBox(height: 12),
                            InkWell(
                              key: const Key('onboarding-date-field'),
                              onTap: _pickDate,
                              borderRadius: BorderRadius.circular(14),
                              child: InputDecorator(
                                decoration: InputDecoration(
                                  labelText: l10n.profileBirthDateLabel,
                                  errorText: birthDateError?.message(l10n),
                                ),
                                child: Row(
                                  children: <Widget>[
                                    Icon(
                                      Icons.event_outlined,
                                      size: 18,
                                      color: context.appColors.muted,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _selectedDate?.formatLong(locale) ??
                                            l10n.profileBirthDateHint,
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
                                      key: Key(
                                        'onboarding-interest-${interest.name}',
                                      ),
                                      label: Text(interest.label(l10n)),
                                      selected: _selectedInterests.contains(
                                        interest,
                                      ),
                                      onSelected: (selected) {
                                        setState(() {
                                          if (selected) {
                                            _selectedInterests.add(interest);
                                          } else {
                                            _selectedInterests.remove(interest);
                                          }
                                        });
                                      },
                                    ),
                                  )
                                  .toList(),
                            ),
                            if (state.saveFailure != null) ...<Widget>[
                              const SizedBox(height: 16),
                              Text(
                                state.saveFailure!.localizedMessage(l10n),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.error,
                                ),
                              ),
                            ],
                            const SizedBox(height: 24),
                            FilledButton(
                              key: const Key('onboarding-start-button'),
                              onPressed: state.isSaving ? null : _submit,
                              child: state.isSaving
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(l10n.actionStart),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
