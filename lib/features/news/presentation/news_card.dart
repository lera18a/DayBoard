import 'package:day_board/core/ui/link_launcher.dart';
import 'package:day_board/core/ui/theme/app_colors.dart';
import 'package:day_board/features/news/domain/news_mark.dart';
import 'package:day_board/features/news/domain/news_ranking.dart';
import 'package:day_board/features/news/presentation/news_l10n.dart';
import 'package:day_board/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class NewsCard extends StatelessWidget {
  const NewsCard({
    super.key,
    required this.ranked,
    required this.now,
    required this.linkLauncher,
    required this.mark,
    required this.onLike,
    required this.onDislike,
  });

  final RankedArticle ranked;
  final DateTime now;
  final LinkLauncher linkLauncher;
  final NewsMark? mark;
  final VoidCallback onLike;
  final VoidCallback onDislike;

  Future<void> _open() async {
    final article = ranked.article;
    if (!article.hasSafeUrl) {
      return;
    }
    await linkLauncher.open(Uri.parse(article.url));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final article = ranked.article;
    final relative = formatRelativeTime(article.publishedAt, now, l10n, locale);
    final absolute = formatAbsoluteTime(article.publishedAt, locale);
    final reasons = ranked.reasons.take(3).toList();

    return Semantics(
      link: true,
      label: '${article.title}. ${article.source}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: Key('news-card-${article.id}'),
          onTap: article.hasSafeUrl ? _open : null,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.appColors.softSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.appColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (article.imageUrl != null) ...<Widget>[
                  _ArticleImage(url: article.imageUrl!),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              article.title,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall,
                            ),
                          ),
                          if (ranked.movement != null &&
                              ranked.movement != 0) ...<Widget>[
                            const SizedBox(width: 8),
                            _MovementBadge(movement: ranked.movement!),
                          ],
                        ],
                      ),
                      if (article.description != null) ...<Widget>[
                        const SizedBox(height: 6),
                        Text(
                          article.description!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                      if (reasons.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: reasons
                              .map(
                                (reason) => _ReasonChip(
                                  label: newsReasonLabel(
                                    reason,
                                    l10n,
                                    locale,
                                    now,
                                    article.publishedAt,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              article.source,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelMedium,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text('·', style: theme.textTheme.labelMedium),
                          const SizedBox(width: 6),
                          Tooltip(
                            message: absolute,
                            child: Text(
                              relative,
                              style: theme.textTheme.labelMedium,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            key: Key('news-like-${article.id}'),
                            onPressed: onLike,
                            tooltip: l10n.newsLike,
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              mark?.signal == NewsSignal.like
                                  ? Icons.thumb_up_alt
                                  : Icons.thumb_up_alt_outlined,
                              size: 18,
                              color: mark?.signal == NewsSignal.like
                                  ? theme.colorScheme.primary
                                  : context.appColors.muted,
                            ),
                          ),
                          IconButton(
                            key: Key('news-dislike-${article.id}'),
                            onPressed: onDislike,
                            tooltip: l10n.newsDislike,
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              mark?.signal == NewsSignal.dislike
                                  ? Icons.thumb_down_alt
                                  : Icons.thumb_down_alt_outlined,
                              size: 18,
                              color: mark?.signal == NewsSignal.dislike
                                  ? theme.colorScheme.error
                                  : context.appColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MovementBadge extends StatelessWidget {
  const _MovementBadge({required this.movement});

  final int movement;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final up = movement > 0;
    final value = movement.abs();
    return Tooltip(
      message: up ? l10n.newsRankUp(value) : l10n.newsRankDown(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: up
              ? context.appColors.success.withValues(alpha: 0.12)
              : context.appColors.error.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          '${up ? '↑' : '↓'}$value',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: up ? context.appColors.success : context.appColors.error,
          ),
        ),
      ),
    );
  }
}

class _ReasonChip extends StatelessWidget {
  const _ReasonChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: context.appColors.background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: context.appColors.border),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall,
      ),
    );
  }
}

class _ArticleImage extends StatelessWidget {
  const _ArticleImage({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 96,
        height: 96,
        child: Image.network(
          url,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
              const _ImagePlaceholder(),
          loadingBuilder: (context, child, progress) {
            if (progress == null) {
              return child;
            }
            return const _ImagePlaceholder();
          },
        ),
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: context.appColors.border,
      alignment: Alignment.center,
      child: Icon(
        Icons.image_not_supported_outlined,
        color: context.appColors.muted,
        size: 24,
      ),
    );
  }
}
