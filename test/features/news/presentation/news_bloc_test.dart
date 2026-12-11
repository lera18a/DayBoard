import 'package:day_board/core/config/app_config.dart';
import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/interest.dart';
import 'package:day_board/features/news/domain/news_article.dart';
import 'package:day_board/features/news/domain/news_feed.dart';
import 'package:day_board/features/news/domain/news_mark.dart';
import 'package:day_board/features/news/presentation/news_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_news_marks_repository.dart';
import '../../../helpers/fake_news_repository.dart';
import '../../../helpers/fixed_clock.dart';

void main() {
  final clock = FixedClock(DateTime.utc(2026, 12, 11, 12));
  const config = AppConfig(currentsApiKey: 'key', vedikaApiKey: '');
  const noKeyConfig = AppConfig(currentsApiKey: '', vedikaApiKey: '');

  NewsArticle article(String id) {
    return NewsArticle(
      id: id,
      title: 'Article $id',
      url: 'https://example.com/$id',
      source: 'example.com',
      publishedAt: DateTime.utc(2026, 12, 11, 10),
      language: 'ru',
    );
  }

  NewsFeed feed(String locale, List<NewsArticle> articles, {DateTime? at}) {
    return NewsFeed(
      locale: locale,
      fetchedAt: at ?? DateTime.utc(2026, 12, 11, 11, 50),
      articles: articles,
    );
  }

  NewsBloc createBloc(
    FakeNewsRepository repository, {
    FakeNewsMarksRepository? marksRepository,
    AppConfig appConfig = config,
    String locale = 'ru',
  }) {
    final marks = marksRepository ?? FakeNewsMarksRepository();
    return NewsBloc(
      repository: repository,
      marksRepository: marks,
      config: appConfig,
      clock: clock,
      initialLocale: locale,
    );
  }

  Future<NewsReady> startAndWait(NewsBloc bloc) async {
    bloc.add(const NewsStarted());
    final state = await bloc.stream.firstWhere(
      (state) => state is NewsReady,
    );
    return state as NewsReady;
  }

  Future<NewsReady> waitFor(
    NewsBloc bloc,
    bool Function(NewsReady state) predicate,
  ) async {
    final state = await bloc.stream.firstWhere(
      (state) => state is NewsReady && predicate(state),
    );
    return state as NewsReady;
  }

  test('loads fresh cache without a request', () async {
    final repository = FakeNewsRepository(
      articles: <NewsArticle>[article('fetched')],
      caches: <String, NewsFeed>{
        'ru': feed('ru', <NewsArticle>[article('cached')]),
      },
    );
    final bloc = createBloc(repository);

    final state = await startAndWait(bloc);
    await Future<void>.delayed(Duration.zero);

    expect(state.articles.single.id, 'cached');
    expect(state.isRefreshing, isFalse);
    expect(repository.fetchCalls, 0);
  });

  test('refreshes a stale cache and keeps cached articles until loaded', () async {
    final repository = FakeNewsRepository(
      articles: <NewsArticle>[article('fetched')],
      caches: <String, NewsFeed>{
        'ru': feed(
          'ru',
          <NewsArticle>[article('cached')],
          at: DateTime.utc(2026, 12, 11, 11, 40),
        ),
      },
    );
    final bloc = createBloc(repository);

    final first = await startAndWait(bloc);
    expect(first.articles.single.id, 'cached');
    expect(first.isRefreshing, isTrue);

    final finalState = await waitFor(bloc, (state) => !state.isRefreshing);
    expect(finalState.articles.single.id, 'fetched');
    expect(repository.fetchCalls, 1);
  });

  test('fetches without cache and writes it', () async {
    final repository = FakeNewsRepository(
      articles: <NewsArticle>[article('one')],
    );
    final bloc = createBloc(repository);

    final state = await startAndWait(bloc);
    await Future<void>.delayed(Duration.zero);

    expect(state.articles.single.id, 'one');
    expect(repository.fetchCalls, 1);
    expect(repository.caches['ru'], isNotNull);
  });

  test('manual refresh requests a new feed', () async {
    final repository = FakeNewsRepository(
      caches: <String, NewsFeed>{
        'ru': feed('ru', <NewsArticle>[article('cached')]),
      },
    );
    final bloc = createBloc(repository);
    await startAndWait(bloc);

    bloc.add(const NewsRefreshRequested());

    final state = await waitFor(bloc, (state) => !state.isRefreshing);
    expect(repository.fetchCalls, 1);
    expect(state.articles, isEmpty);
  });

  test('keeps cache and exposes a source failure when refresh fails', () async {
    final repository = FakeNewsRepository(
      caches: <String, NewsFeed>{
        'ru': feed(
          'ru',
          <NewsArticle>[article('cached')],
          at: DateTime.utc(2026, 12, 11, 11, 40),
        ),
      },
    )..fetchFailure = const NetworkFailure();
    final bloc = createBloc(repository);

    bloc.add(const NewsStarted());
    final state = await waitFor(
      bloc,
      (state) => state.sourceFailure is NetworkFailure,
    );

    expect(state.articles.single.id, 'cached');
    expect(state.sourceFailure, isA<NetworkFailure>());
  });

  test('emits a failure when there is no cache and fetch fails', () async {
    final repository = FakeNewsRepository()
      ..fetchFailure = const NetworkFailure();
    final bloc = createBloc(repository);

    bloc.add(const NewsStarted());

    final state = await bloc.stream.firstWhere(
      (state) => state is NewsFailure,
    );
    expect((state as NewsFailure).failure, isA<NetworkFailure>());
  });

  test('shows a setup failure without a key and does not fetch', () async {
    final repository = FakeNewsRepository();
    final bloc = createBloc(repository, appConfig: noKeyConfig);

    bloc.add(const NewsStarted());

    final state = await bloc.stream.firstWhere(
      (state) => state is NewsFailure,
    );
    expect((state as NewsFailure).failure, isA<UnauthorizedFailure>());
    expect(repository.fetchCalls, 0);
  });

  test('switches locale and requests the new language', () async {
    final repository = FakeNewsRepository(
      articles: <NewsArticle>[article('one')],
    );
    final bloc = createBloc(repository);
    await startAndWait(bloc);

    bloc.add(const NewsLocaleChanged('en'));

    final state = await waitFor(
      bloc,
      (state) => !state.isRefreshing && state.articles.isNotEmpty,
    );
    expect(repository.lastLocale, 'en');
    expect(state.articles.single.id, 'one');
  });

  test('applies a changed interest category to the next request', () async {
    final repository = FakeNewsRepository(
      articles: <NewsArticle>[article('one')],
    );
    final bloc = createBloc(repository);
    await startAndWait(bloc);

    bloc.add(
      const NewsInterestsChanged(<Interest>{Interest.technology}),
    );

    await waitFor(bloc, (state) => !state.isRefreshing);
    expect(repository.lastCategories, <String>{'technology'});
  });

  test('exposes partial feeds', () async {
    final repository = FakeNewsRepository(
      articles: <NewsArticle>[article('one')],
      partial: true,
    );
    final bloc = createBloc(repository);

    final state = await startAndWait(bloc);

    expect(state.partial, isTrue);
  });

  test('returns an empty ready state for an empty feed', () async {
    final repository = FakeNewsRepository();
    final bloc = createBloc(repository);

    final state = await startAndWait(bloc);

    expect(state.articles, isEmpty);
  });

  test('configures interests before the first request', () async {
    final repository = FakeNewsRepository(
      articles: <NewsArticle>[article('one')],
    );
    final bloc = createBloc(repository);

    bloc.add(
      const NewsConfigured(
        locale: 'ru',
        interests: <Interest>{Interest.technology},
      ),
    );
    bloc.add(const NewsStarted());

    await bloc.stream.firstWhere((state) => state is NewsReady);
    expect(repository.lastCategories, <String>{'technology'});
  });

  test('re-ranks on interest change and refreshes in the background', () async {
    final repository = FakeNewsRepository(
      articles: <NewsArticle>[
        article('a-tech'),
        NewsArticle(
          id: 'b-sport',
          title: 'Sport',
          url: 'https://example.com/sport',
          source: 'example.com',
          publishedAt: DateTime.utc(2026, 12, 11, 9),
          language: 'ru',
          categories: const <String>['sports'],
        ),
      ],
    );
    final bloc = createBloc(repository);
    final initial = await startAndWait(bloc);
    expect(initial.ranking.articles.first.article.id, 'a-tech');

    bloc.add(
      const NewsInterestsChanged(<Interest>{Interest.sports}),
    );

    final state = await waitFor(
      bloc,
      (state) => !state.isRefreshing,
    );
    expect(state.ranking.articles.first.article.id, 'b-sport');
    expect(state.ranking.articles.first.movement, 1);
    expect(repository.lastCategories, <String>{'sports'});
  });

  test('marks an article, reranks and removes the mark', () async {
    final repository = FakeNewsRepository(
      articles: <NewsArticle>[
        article('a-tech'),
        NewsArticle(
          id: 'b-sport',
          title: 'Sport',
          url: 'https://example.com/sport',
          source: 'example.com',
          publishedAt: DateTime.utc(2026, 12, 11, 10),
          language: 'ru',
          categories: const <String>['sports'],
        ),
      ],
    );
    final marks = FakeNewsMarksRepository();
    final bloc = createBloc(repository, marksRepository: marks);
    final initial = await startAndWait(bloc);
    expect(initial.ranking.articles.first.article.id, 'a-tech');

    bloc.add(
      const NewsMarkChanged(
        articleId: 'b-sport',
        signal: NewsSignal.like,
      ),
    );

    final marked = await waitFor(bloc, (state) => state.marks.isNotEmpty);
    expect(marked.ranking.articles.first.article.id, 'b-sport');
    expect(marked.marks.single.signal, NewsSignal.like);
    await Future<void>.delayed(Duration.zero);
    expect(marks.saveCalls, 1);

    bloc.add(
      const NewsMarkChanged(
        articleId: 'b-sport',
        signal: NewsSignal.like,
      ),
    );

    final cleared = await waitFor(bloc, (state) => state.marks.isEmpty);
    expect(cleared.ranking.articles.first.article.id, 'a-tech');
    expect(marks.marks, isEmpty);
  });

  test('loads saved marks and counts them in the summary', () async {
    final repository = FakeNewsRepository(
      articles: <NewsArticle>[
        article('a-tech'),
        NewsArticle(
          id: 'b-sport',
          title: 'Sport',
          url: 'https://example.com/sport',
          source: 'example.com',
          publishedAt: DateTime.utc(2026, 12, 11, 12),
          language: 'ru',
          categories: const <String>['sports'],
        ),
      ],
    );
    final marks = FakeNewsMarksRepository(
      marks: <NewsMark>[
        NewsMark(
          articleId: 'old-1',
          signal: NewsSignal.like,
          categories: const <String>['technology'],
          createdAt: clock.now().toUtc(),
        ),
        NewsMark(
          articleId: 'old-2',
          signal: NewsSignal.like,
          categories: const <String>['technology'],
          createdAt: clock.now().toUtc(),
        ),
        NewsMark(
          articleId: 'b-sport',
          signal: NewsSignal.dislike,
          categories: const <String>['sports'],
          createdAt: clock.now().toUtc(),
        ),
      ],
    );
    final bloc = createBloc(repository, marksRepository: marks);

    final state = await startAndWait(bloc);

    expect(state.marks, hasLength(3));
    expect(state.ranking.summary.likesByInterest[Interest.technology], 2);
    expect(state.ranking.summary.dislikesByInterest[Interest.sports], 1);
    expect(state.ranking.summary.totalMarks, 3);
  });

  test('resets adaptation and keeps the feed', () async {
    final repository = FakeNewsRepository(
      articles: <NewsArticle>[article('one')],
    );
    final marks = FakeNewsMarksRepository(
      marks: <NewsMark>[
        NewsMark(
          articleId: 'one',
          signal: NewsSignal.like,
          categories: const <String>['technology'],
          createdAt: clock.now().toUtc(),
        ),
      ],
    );
    final bloc = createBloc(repository, marksRepository: marks);
    await startAndWait(bloc);

    bloc.add(const NewsResetAdaptationRequested());

    final state = await waitFor(bloc, (state) => state.marks.isEmpty);
    expect(state.articles, hasLength(1));
    expect(marks.clearCalls, 1);
  });
}
