import 'package:day_board/core/ui/link_launcher.dart';
import 'package:day_board/core/ui/theme/app_colors.dart';
import 'package:day_board/features/news/domain/news_article.dart';
import 'package:day_board/features/news/presentation/news_l10n.dart';
import 'package:day_board/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class NewsCard extends StatelessWidget {
  const NewsCard({
    super.key,
    required this.article,
    required this.now,
    required this.linkLauncher,
  });

  final NewsArticle article;
  final DateTime now;
  final LinkLauncher linkLauncher;

  Future<void> _open() async {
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
    final relative = formatRelativeTime(article.publishedAt, now, l10n, locale);
    final absolute = formatAbsoluteTime(article.publishedAt, locale);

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
              color: AppColors.pinkSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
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
                      Text(
                        article.title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall,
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
                      const SizedBox(height: 10),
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
                          Icon(
                            Icons.open_in_new,
                            size: 16,
                            color: article.hasSafeUrl
                                ? theme.colorScheme.primary
                                : AppColors.muted,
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
      color: AppColors.border,
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_not_supported_outlined,
        color: AppColors.muted,
        size: 24,
      ),
    );
  }
}
