import 'package:day_board/core/settings/locale_cubit.dart';
import 'package:day_board/l10n/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class LanguageToggleButton extends StatelessWidget {
  const LanguageToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<LocaleCubit, Locale>(
      builder: (context, locale) {
        final code = locale.languageCode;
        return PopupMenuButton<String>(
          key: const Key('language-toggle-button'),
          tooltip: l10n.settingsLanguage,
          onSelected: (value) {
            context.read<LocaleCubit>().setLanguage(value);
          },
          itemBuilder: (context) => <PopupMenuEntry<String>>[
            PopupMenuItem<String>(
              value: 'ru',
              child: Row(
                children: <Widget>[
                  SizedBox(
                    width: 32,
                    child: Text('RU', style: Theme.of(context).textTheme.labelMedium),
                  ),
                  Text(l10n.languageRussian),
                  if (code == 'ru') ...<Widget>[
                    const SizedBox(width: 8),
                    const Icon(Icons.check, size: 16),
                  ],
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'en',
              child: Row(
                children: <Widget>[
                  SizedBox(
                    width: 32,
                    child: Text('EN', style: Theme.of(context).textTheme.labelMedium),
                  ),
                  Text(l10n.languageEnglish),
                  if (code == 'en') ...<Widget>[
                    const SizedBox(width: 8),
                    const Icon(Icons.check, size: 16),
                  ],
                ],
              ),
            ),
          ],
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(Icons.language, size: 18),
                const SizedBox(width: 4),
                Text(
                  code.toUpperCase(),
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
