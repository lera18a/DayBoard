import 'package:day_board/core/ui/theme/app_colors.dart';
import 'package:day_board/core/ui/widgets/section_tile.dart';
import 'package:day_board/features/profile/domain/interest.dart';
import 'package:day_board/features/profile/presentation/profile_l10n.dart';
import 'package:day_board/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class ProfileInterestsTile extends StatelessWidget {
  const ProfileInterestsTile({
    super.key,
    required this.interests,
    required this.onEdit,
  });

  final Set<Interest> interests;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sortedInterests = interests.toList()
      ..sort((first, second) => first.index.compareTo(second.index));

    return SectionTile(
      key: const Key('profile-interests-tile'),
      title: l10n.profileInterestsTitle,
      icon: Icons.interests_outlined,
      action: TextButton.icon(
        key: const Key('profile-interests-edit-button'),
        onPressed: onEdit,
        icon: const Icon(Icons.edit_outlined, size: 18),
        label: Text(l10n.profileEdit),
      ),
      child: sortedInterests.isEmpty
          ? Text(
              l10n.profileNoInterests,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.muted),
            )
          : Wrap(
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
    );
  }
}
