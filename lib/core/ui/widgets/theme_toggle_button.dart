import 'package:day_board/core/settings/theme_cubit.dart';
import 'package:day_board/l10n/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, mode) {
        return IconButton(
          key: const Key('theme-toggle-button'),
          onPressed: () => context.read<ThemeCubit>().toggle(
            Theme.of(context).brightness,
          ),
          tooltip: isDark ? l10n.themeSwitchToLight : l10n.themeSwitchToDark,
          icon: Icon(
            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
        );
      },
    );
  }
}
