import 'dart:math' as math;

import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/ui/link_launcher.dart';
import 'package:day_board/core/ui/theme/app_colors.dart';
import 'package:day_board/core/ui/widgets/section_tile.dart';
import 'package:day_board/features/news/domain/news_mark.dart';
import 'package:day_board/features/news/domain/news_ranking.dart';
import 'package:day_board/features/news/presentation/news_bloc.dart';
import 'package:day_board/features/news/presentation/news_card.dart';
import 'package:day_board/features/news/presentation/news_influence_sheet.dart';
import 'package:day_board/features/news/presentation/news_l10n.dart';
import 'package:day_board/l10n/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class NewsTile extends StatelessWidget {
  const NewsTile({
    super.key,
    this.linkLauncher = const UrlLinkLauncher(),
  });

  final LinkLauncher linkLauncher;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SectionTile(
      key: const Key('news-tile'),
      title: l10n.newsTitle,
      icon: Icons.newspaper_outlined,
      action: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          BlocBuilder<NewsBloc, NewsState>(
            builder: (context, state) {
              return IconButton(
                key: const Key('news-influence-button'),
                onPressed: state is NewsReady
                    ? () => showNewsInfluenceSheet(context)
                    : null,
                tooltip: l10n.newsWhyThisFeed,
                icon: Icon(Icons.info_outline),
              );
            },
          ),
          BlocBuilder<NewsBloc, NewsState>(
            builder: (context, state) {
              final isRefreshing = state is NewsReady && state.isRefreshing;
              return IconButton(
                key: const Key('news-refresh'),
                onPressed: () {
                  context.read<NewsBloc>().add(const NewsRefreshRequested());
                },
                tooltip: l10n.newsRefresh,
                icon: isRefreshing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(Icons.refresh),
              );
            },
          ),
        ],
      ),
      child: BlocBuilder<NewsBloc, NewsState>(
        builder: (context, state) {
          if (state is NewsLoading) {
            return const _NewsSkeleton();
          }
          if (state is NewsFailure) {
            if (state.failure is UnauthorizedFailure) {
              return _SetupState(linkLauncher: linkLauncher);
            }
            return _FailureState(failure: state.failure);
          }
          if (state is! NewsReady) {
            return const SizedBox.shrink();
          }

          final bloc = context.read<NewsBloc>();
          final now = bloc.clock.now();
          final locale = Localizations.localeOf(context);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    Icons.update,
                    size: 14,
                    color: context.appColors.muted,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l10n.newsUpdated(
                        formatRelativeTime(state.fetchedAt, now, l10n, locale),
                      ),
                      key: const Key('news-updated'),
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ),
                  if (state.isRefreshing)
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
              if (state.sourceFailure != null) ...<Widget>[
                const SizedBox(height: 10),
                _CacheBanner(
                  failure: state.sourceFailure!,
                  fetchedAt: state.fetchedAt,
                ),
              ],
              if (state.marksFailure != null) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  state.marksFailure!.localizedMessage(l10n),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
              if (state.partial) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  l10n.newsPartial,
                  key: const Key('news-partial-notice'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 12),
              if (state.ranking.articles.isEmpty)
                _EmptyState(
                  onRefresh: () {
                    context.read<NewsBloc>().add(
                      const NewsRefreshRequested(),
                    );
                  },
                )
              else
                _ScrollableNewsList(
                  ranked: state.ranking.articles,
                  marks: state.marks,
                  now: now,
                  linkLauncher: linkLauncher,
                  onMark: (articleId, signal) {
                    bloc.add(
                      NewsMarkChanged(articleId: articleId, signal: signal),
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ScrollableNewsList extends StatefulWidget {
  const _ScrollableNewsList({
    required this.ranked,
    required this.marks,
    required this.now,
    required this.linkLauncher,
    required this.onMark,
  });

  final List<RankedArticle> ranked;
  final List<NewsMark> marks;
  final DateTime now;
  final LinkLauncher linkLauncher;
  final void Function(String articleId, NewsSignal signal) onMark;

  @override
  State<_ScrollableNewsList> createState() => _ScrollableNewsListState();
}

class _ScrollableNewsListState extends State<_ScrollableNewsList> {
  static const int _pageSize = 20;

  final ScrollController _controller = ScrollController();
  late int _visibleCount;
  bool _showArrow = false;

  @override
  void initState() {
    super.initState();
    _visibleCount = math.min(_pageSize, widget.ranked.length);
    _controller.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateArrow());
  }

  @override
  void didUpdateWidget(covariant _ScrollableNewsList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ranked.length != widget.ranked.length) {
      _visibleCount = math.min(_pageSize, widget.ranked.length);
    } else if (_visibleCount > widget.ranked.length) {
      _visibleCount = widget.ranked.length;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateArrow());
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    final position = _controller.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      _loadMore();
    }
    _updateArrow();
  }

  void _updateArrow() {
    if (!_controller.hasClients) {
      return;
    }
    final position = _controller.position;
    final hasMorePages = _visibleCount < widget.ranked.length;
    final hasMoreScroll =
        position.maxScrollExtent > 0 &&
        position.pixels < position.maxScrollExtent - 8;
    final shouldShow = hasMorePages || hasMoreScroll;
    if (shouldShow != _showArrow) {
      setState(() {
        _showArrow = shouldShow;
      });
    }
  }

  void _loadMore() {
    if (_visibleCount >= widget.ranked.length) {
      return;
    }
    setState(() {
      _visibleCount = math.min(
        _visibleCount + _pageSize,
        widget.ranked.length,
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateArrow());
  }

  Future<void> _scrollDown() async {
    if (!_controller.hasClients) {
      return;
    }
    final position = _controller.position;
    final atEnd = position.pixels >= position.maxScrollExtent - 8;
    if (atEnd && _visibleCount < widget.ranked.length) {
      _loadMore();
      return;
    }
    await _controller.animateTo(
      position.maxScrollExtent,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  NewsMark? _markFor(String articleId) {
    for (final mark in widget.marks) {
      if (mark.articleId == articleId) {
        return mark;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final visible = widget.ranked.take(_visibleCount).toList();

    return SizedBox(
      height: 560,
      child: Stack(
        children: <Widget>[
          Scrollbar(
            controller: _controller,
            thumbVisibility: true,
            child: ListView.separated(
              key: const Key('news-list'),
              controller: _controller,
              padding: const EdgeInsets.only(right: 8, bottom: 56),
              itemCount: visible.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final ranked = visible[index];
                return NewsCard(
                  ranked: ranked,
                  now: widget.now,
                  linkLauncher: widget.linkLauncher,
                  mark: _markFor(ranked.article.id),
                  onLike: () => widget.onMark(
                    ranked.article.id,
                    NewsSignal.like,
                  ),
                  onDislike: () => widget.onMark(
                    ranked.article.id,
                    NewsSignal.dislike,
                  ),
                );
              },
            ),
          ),
          if (_showArrow)
            Positioned(
              right: 12,
              bottom: 8,
              child: Tooltip(
                message: l10n.newsScrollDown,
                child: IconButton.filledTonal(
                  key: const Key('news-scroll-arrow'),
                  onPressed: _scrollDown,
                  icon: Icon(Icons.keyboard_arrow_down),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SetupState extends StatelessWidget {
  const _SetupState({required this.linkLauncher});

  final LinkLauncher linkLauncher;

  Future<void> _openReadme() async {
    await linkLauncher.open(Uri.base.resolve('README.md'));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Container(
      key: const Key('news-setup-state'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.appColors.softSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.appColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.key_outlined, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.newsSetupTitle,
                  style: theme.textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(l10n.newsSetupBody, style: theme.textTheme.bodySmall),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: context.appColors.background,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: context.appColors.border),
            ),
            child: SelectableText(
              l10n.newsSetupCommand,
              style: theme.textTheme.bodySmall?.copyWith(
                fontFamily: 'monospace',
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.newsSetupBuildNote,
            style: theme.textTheme.labelSmall?.copyWith(
              color: context.appColors.muted,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            key: const Key('news-readme-button'),
            onPressed: _openReadme,
            icon: Icon(Icons.menu_book_outlined, size: 18),
            label: Text(l10n.newsSetupReadme),
          ),
        ],
      ),
    );
  }
}

class _FailureState extends StatelessWidget {
  const _FailureState({required this.failure});

  final AppFailure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      key: const Key('news-error-state'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.appColors.softSurface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: <Widget>[
          Icon(Icons.cloud_off_outlined, size: 32),
          const SizedBox(height: 8),
          Text(
            failure.localizedMessage(l10n),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('news-retry-button'),
            onPressed: () {
              context.read<NewsBloc>().add(const NewsRefreshRequested());
            },
            child: Text(l10n.actionRetry),
          ),
        ],
      ),
    );
  }
}

class _CacheBanner extends StatelessWidget {
  const _CacheBanner({required this.failure, required this.fetchedAt});

  final AppFailure failure;
  final DateTime fetchedAt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    return Container(
      key: const Key('news-cache-banner'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.appColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.error.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            Icons.info_outline,
            size: 18,
            color: theme.colorScheme.error,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  failure.localizedMessage(l10n),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.newsCached(formatCacheTime(fetchedAt, locale)),
                  style: theme.textTheme.labelMedium,
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              context.read<NewsBloc>().add(const NewsRefreshRequested());
            },
            child: Text(l10n.actionRetry),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onRefresh});

  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      key: const Key('news-empty-state'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.appColors.softSurface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: <Widget>[
          Text(
            l10n.newsEmpty,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          FilledButton.tonal(
            onPressed: onRefresh,
            child: Text(l10n.actionRefresh),
          ),
        ],
      ),
    );
  }
}

class _NewsSkeleton extends StatelessWidget {
  const _NewsSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('news-skeleton'),
      children: <Widget>[
        for (var index = 0; index < 3; index++)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            height: 96,
            decoration: BoxDecoration(
              color: context.appColors.softSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.appColors.border),
            ),
          ),
      ],
    );
  }
}
