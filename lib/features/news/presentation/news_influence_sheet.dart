import 'package:day_board/core/domain/interest.dart';
import 'package:day_board/core/ui/format/interest_l10n.dart';
import 'package:day_board/features/news/domain/news_ranking.dart';
import 'package:day_board/features/news/presentation/news_bloc.dart';
import 'package:day_board/l10n/app_localizations.dart';
import 'package:day_board/l10n/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showNewsInfluenceSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => const NewsInfluenceSheet(),
  );
}

class NewsInfluenceSheet extends StatelessWidget {
  const NewsInfluenceSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NewsBloc, NewsState>(
      builder: (context, state) {
        if (state is! NewsReady) {
          return const SizedBox.shrink();
        }
        final l10n = context.l10n;
        final theme = Theme.of(context);
        final summary = state.ranking.summary;

        return SafeArea(
          top: false,
          child: SingleChildScrollView(
            key: const Key('news-influence-sheet'),
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        l10n.newsWhyThisFeed,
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
                const SizedBox(height: 12),
                Text(
                  l10n.newsInfluenceInterests,
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                if (summary.interests.isEmpty)
                  Text(
                    l10n.profileNoInterests,
                    style: theme.textTheme.bodySmall,
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: summary.interests
                        .map(
                          (interest) => Chip(
                            label: Text(interest.label(l10n)),
                          ),
                        )
                        .toList(),
                  ),
                const SizedBox(height: 20),
                Text(
                  l10n.newsInfluenceLearned,
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                ..._learnedRows(summary, l10n, theme),
                if (!summary.hasMarks) ...<Widget>[
                  Text(
                    l10n.newsInfluenceNoMarks,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  l10n.newsInfluenceMarks(summary.totalMarks),
                  style: theme.textTheme.labelMedium,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.newsInfluenceRecency,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.newsInfluenceDiversity,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 24),
                FilledButton.tonalIcon(
                  key: const Key('news-reset-adaptation'),
                  onPressed: summary.hasMarks
                      ? () => _confirmReset(context)
                      : null,
                  icon: const Icon(Icons.restart_alt, size: 18),
                  label: Text(l10n.newsResetAdaptation),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _learnedRows(
    RankingSummary summary,
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    final interests = <Interest>{
      ...summary.likesByInterest.keys,
      ...summary.dislikesByInterest.keys,
    }.toList()
      ..sort((first, second) => first.index.compareTo(second.index));

    return interests
        .map(
          (interest) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    interest.label(l10n),
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                Text(
                  '+${summary.likesByInterest[interest] ?? 0} / '
                  '-${summary.dislikesByInterest[interest] ?? 0}',
                  style: theme.textTheme.labelMedium,
                ),
              ],
            ),
          ),
        )
        .toList();
  }

  Future<void> _confirmReset(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.newsResetAdaptation),
        content: Text(l10n.newsResetAdaptationBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            key: const Key('news-reset-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.newsResetAdaptationConfirm),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<NewsBloc>().add(const NewsResetAdaptationRequested());
    }
  }
}
