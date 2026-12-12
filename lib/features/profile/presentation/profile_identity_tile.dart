import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/domain/interest.dart';
import 'package:day_board/core/ui/theme/app_colors.dart';
import 'package:day_board/core/ui/widgets/section_tile.dart';
import 'package:day_board/features/profile/domain/user_profile.dart';
import 'package:day_board/features/profile/presentation/profile_l10n.dart';
import 'package:day_board/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class ProfileIdentityTile extends StatelessWidget {
  const ProfileIdentityTile({
    super.key,
    required this.profile,
    required this.today,
    required this.onEdit,
    required this.onReset,
  });

  final UserProfile profile;
  final DateOnly today;
  final VoidCallback onEdit;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final name = profile.name.trim();
    final greeting = name.isEmpty
        ? l10n.profileGreetingAnonymous
        : l10n.profileGreeting(name);

    return SectionTile(
      key: const Key('profile-identity-tile'),
      title: l10n.profileTitle,
      icon: Icons.person_outline,
      action: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          IconButton(
            key: const Key('profile-edit-button'),
            onPressed: onEdit,
            tooltip: l10n.profileEdit,
            icon: Icon(Icons.edit_outlined),
          ),
          PopupMenuButton<String>(
            key: const Key('profile-menu-button'),
            onSelected: (value) {
              if (value == 'reset') {
                onReset();
              }
            },
            itemBuilder: (context) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'reset',
                child: Text(l10n.profileReset),
              ),
            ],
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              CircleAvatar(
                radius: 30,
                backgroundColor: context.appColors.primary,
                foregroundColor: context.appColors.background,
                child: Text(
                  _avatarLabel(name, profile.zodiac.symbol),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: context.appColors.background,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      greeting,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        _MetaChip(
                          icon: Icons.event_outlined,
                          label: profile.birthDate.formatLong(locale),
                        ),
                        _MetaChip(
                          icon: Icons.cake_outlined,
                          label: l10n.profileAgeYears(profile.ageOn(today)),
                        ),
                        _MetaChip(
                          label:
                              '${profile.zodiac.symbol} ${profile.zodiac.label(l10n)}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Divider(height: 1),
          const SizedBox(height: 12),
          _InterestsSection(
            interests: profile.interests,
            onEdit: onEdit,
          ),
        ],
      ),
    );
  }

  String _avatarLabel(String name, String zodiacSymbol) {
    if (name.isEmpty) {
      return zodiacSymbol;
    }
    final parts = name.split(RegExp(r'\s+')).where((part) => part.isNotEmpty);
    final letters = parts.take(2).map((part) => part.substring(0, 1)).join();
    return letters.toUpperCase();
  }
}

class _InterestsSection extends StatelessWidget {
  const _InterestsSection({
    required this.interests,
    required this.onEdit,
  });

  final Set<Interest> interests;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final sortedInterests = interests.toList()
      ..sort((first, second) => first.index.compareTo(second.index));

    return Column(
      key: const Key('profile-interests-section'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                l10n.profileInterestsTitle,
                style: theme.textTheme.titleSmall,
              ),
            ),
            TextButton.icon(
              key: const Key('profile-interests-edit-button'),
              onPressed: onEdit,
              icon: Icon(Icons.edit_outlined, size: 16),
              label: Text(l10n.profileEdit),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (sortedInterests.isEmpty)
          Text(
            l10n.profileNoInterests,
            style: theme.textTheme.bodySmall?.copyWith(color: context.appColors.muted),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: sortedInterests
                .map(
                  (interest) => Chip(
                    key: Key('interest-chip-${interest.name}'),
                    label: Text(interest.label(l10n)),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.label, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: context.appColors.softSurface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: context.appColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 14, color: context.appColors.muted),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
        ],
      ),
    );
  }
}
