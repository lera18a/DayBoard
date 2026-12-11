import 'package:day_board/features/profile/presentation/profile_bloc.dart';
import 'package:day_board/features/profile/presentation/profile_edit_sheet.dart';
import 'package:day_board/features/profile/presentation/profile_identity_tile.dart';
import 'package:day_board/features/profile/presentation/profile_interests_tile.dart';
import 'package:day_board/l10n/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class ProfileTilesView extends StatelessWidget {
  const ProfileTilesView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        if (state is! ProfileLoaded || state.profile == null) {
          return const SizedBox.shrink();
        }
        final profile = state.profile!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ProfileIdentityTile(
              profile: profile,
              today: state.today,
              onEdit: () => showProfileEditSheet(context),
              onReset: () => _confirmReset(context),
            ),
            const SizedBox(height: 16),
            ProfileInterestsTile(
              interests: profile.interests,
              onEdit: () => showProfileEditSheet(context),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.profileResetTitle),
        content: Text(l10n.profileResetBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.profileResetConfirm),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      context.read<ProfileBloc>().add(const ProfileResetRequested());
    }
  }
}
