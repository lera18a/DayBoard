import 'package:day_board/core/config/app_config.dart';
import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/interest.dart';
import 'package:day_board/features/news/domain/news_article.dart';
import 'package:day_board/features/news/domain/news_feed.dart';
import 'package:day_board/features/news/domain/news_mark.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_news_marks_repository.dart';
import '../../../helpers/fake_news_repository.dart';
import '../../../helpers/fixed_clock.dart';
import '../../../helpers/news_test_app.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
  });

  final clock = FixedClock(DateTime.utc(2026, 12, 11, 12));
  const config = AppConfig(currentsApiKey: 'key', vedikaApiKey: '');
  const noKeyConfig = AppConfig(currentsApiKey: '', vedikaApiKey: '');

  NewsArticle article({
    String id = 'article-1',
    String title = 'Title',
    String source = 'example.com',
    String? description = 'Description',
    DateTime? publishedAt,
    String url = 'https://example.com/article',
    List<String> categories = const <String>['technology'],
  }) {
    return NewsArticle(
      id: id,
      title: title,
      url: url,
      source: source,
      publishedAt: publishedAt ?? DateTime.utc(2026, 12, 11, 10),
      language: 'ru',
      description: description,
      categories: categories,
    );
  }

  Future<RecordingLinkLauncher> pumpNews(
    WidgetTester tester, {
    required FakeNewsRepository repository,
    FakeNewsMarksRepository? marksRepository,
    AppConfig appConfig = config,
    Locale locale = const Locale('en'),
    RecordingLinkLauncher? launcher,
    Set<Interest> interests = const <Interest>{},
  }) async {
    final effectiveLauncher = launcher ?? RecordingLinkLauncher();
    await tester.pumpWidget(
      buildNewsTestApp(
        repository: repository,
        clock: clock,
        config: appConfig,
        locale: locale,
        linkLauncher: effectiveLauncher,
        marksRepository: marksRepository,
        interests: interests,
      ),
    );
    await tester.pumpAndSettle();
    return effectiveLauncher;
  }

  testWidgets('renders article cards and opens the original link', (
    tester,
  ) async {
    final repository = FakeNewsRepository(
      articles: <NewsArticle>[
        article(
          title: 'A long and useful headline',
          source: 'example.com',
          description: 'Short description',
        ),
      ],
    );
    final launcher = await pumpNews(tester, repository: repository);

    expect(find.text('A long and useful headline'), findsOneWidget);
    expect(find.text('example.com'), findsOneWidget);
    expect(find.text('2 hours ago'), findsOneWidget);
    expect(find.text('Short description'), findsOneWidget);
    expect(find.byKey(const Key('news-updated')), findsOneWidget);

    await tester.tap(find.byKey(const Key('news-card-article-1')));
    await tester.pumpAndSettle();

    expect(launcher.opened.single.toString(), 'https://example.com/article');
  });

  testWidgets('shows the setup state without an API key', (tester) async {
    final launcher = await pumpNews(
      tester,
      repository: FakeNewsRepository(),
      appConfig: noKeyConfig,
    );

    expect(find.byKey(const Key('news-setup-state')), findsOneWidget);
    expect(find.text('News API key is not configured'), findsOneWidget);
    expect(find.textContaining('CURRENTS_API_KEY'), findsWidgets);

    await tester.tap(find.byKey(const Key('news-readme-button')));
    await tester.pumpAndSettle();

    expect(launcher.opened.single.path, endsWith('README.md'));
  });

  testWidgets('shows an empty state', (tester) async {
    await pumpNews(tester, repository: FakeNewsRepository());

    expect(find.byKey(const Key('news-empty-state')), findsOneWidget);
    expect(find.text('No news found. Try refreshing.'), findsOneWidget);
  });

  testWidgets('shows an error and retries', (tester) async {
    final repository = FakeNewsRepository()
      ..fetchFailure = const NetworkFailure();
    await pumpNews(tester, repository: repository);

    expect(find.byKey(const Key('news-error-state')), findsOneWidget);
    expect(find.byKey(const Key('news-retry-button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('news-retry-button')));
    await tester.pumpAndSettle();

    expect(repository.fetchCalls, 2);
  });

  testWidgets('keeps cached articles with a source failure banner', (
    tester,
  ) async {
    final repository = FakeNewsRepository(
      caches: <String, NewsFeed>{
        'en': NewsFeed(
          locale: 'en',
          fetchedAt: DateTime.utc(2026, 12, 11, 11, 40),
          articles: <NewsArticle>[article(title: 'Cached headline')],
        ),
      },
    )..fetchFailure = const NetworkFailure();

    await pumpNews(tester, repository: repository);

    expect(find.byKey(const Key('news-cache-banner')), findsOneWidget);
    expect(find.text('Cached headline'), findsOneWidget);
    expect(find.textContaining('Saved news from'), findsOneWidget);
  });

  testWidgets('shows a partial source notice', (tester) async {
    final repository = FakeNewsRepository(
      articles: <NewsArticle>[article()],
      partial: true,
    );

    await pumpNews(tester, repository: repository);

    expect(find.byKey(const Key('news-partial-notice')), findsOneWidget);
  });

  testWidgets('shows a loading skeleton before the first feed arrives', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildNewsTestApp(
        repository: FakeNewsRepository(
          articles: <NewsArticle>[article()],
        ),
        clock: clock,
      ),
    );

    expect(find.byKey(const Key('news-skeleton')), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byKey(const Key('news-skeleton')), findsNothing);
  });

  testWidgets('shows a quota error state', (tester) async {
    final repository = FakeNewsRepository()
      ..fetchFailure = const QuotaFailure(retryAfterSeconds: 60);

    await pumpNews(tester, repository: repository);

    expect(find.byKey(const Key('news-error-state')), findsOneWidget);
    expect(find.textContaining('Daily limit'), findsOneWidget);
  });

  testWidgets('shows a scroll arrow for a long feed', (tester) async {
    final repository = FakeNewsRepository(
      articles: <NewsArticle>[
        for (var index = 0; index < 20; index++)
          article(id: 'article-$index', title: 'Headline $index'),
      ],
    );

    await pumpNews(tester, repository: repository);

    expect(find.byKey(const Key('news-scroll-arrow')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('news-scroll-arrow')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('news-scroll-arrow')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('news-scroll-arrow')), findsNothing);
  });

  testWidgets('refresh button triggers a new fetch', (tester) async {
    final repository = FakeNewsRepository(
      caches: <String, NewsFeed>{
        'en': NewsFeed(
          locale: 'en',
          fetchedAt: DateTime.utc(2026, 12, 11, 11, 55),
          articles: <NewsArticle>[article()],
        ),
      },
    );

    await pumpNews(tester, repository: repository);
    expect(repository.fetchCalls, 0);

    await tester.tap(find.byKey(const Key('news-refresh')));
    await tester.pumpAndSettle();

    expect(repository.fetchCalls, 1);
  });

  testWidgets('renders Russian labels and relative time', (tester) async {
    await pumpNews(
      tester,
      repository: FakeNewsRepository(
        articles: <NewsArticle>[article(title: 'Новость')],
      ),
      locale: const Locale('ru'),
    );

    expect(find.text('Новости'), findsOneWidget);
    expect(find.text('Новость'), findsOneWidget);
    expect(find.textContaining('Обновлено'), findsOneWidget);
    expect(find.text('2 часа назад'), findsOneWidget);
  });

  testWidgets('shows interest reasons and personalization marks', (
    tester,
  ) async {
    final marks = FakeNewsMarksRepository();
    await pumpNews(
      tester,
      repository: FakeNewsRepository(
        articles: <NewsArticle>[article()],
      ),
      marksRepository: marks,
      interests: const <Interest>{Interest.technology},
    );

    expect(find.textContaining('Matches your interest'), findsOneWidget);

    await tester.tap(find.byKey(const Key('news-like-article-1')));
    await tester.pumpAndSettle();

    expect(marks.marks, hasLength(1));
    expect(marks.marks.single.signal, NewsSignal.like);
    expect(find.byIcon(Icons.thumb_up_alt), findsOneWidget);

    await tester.tap(find.byKey(const Key('news-like-article-1')));
    await tester.pumpAndSettle();

    expect(marks.marks, isEmpty);
    expect(find.byIcon(Icons.thumb_up_alt), findsNothing);
  });

  testWidgets('opens the influence panel and resets adaptation', (
    tester,
  ) async {
    final marks = FakeNewsMarksRepository(
      marks: <NewsMark>[
        NewsMark(
          articleId: 'article-1',
          signal: NewsSignal.like,
          categories: const <String>['technology'],
          createdAt: DateTime.utc(2026, 12, 11, 11),
        ),
      ],
    );
    await pumpNews(
      tester,
      repository: FakeNewsRepository(
        articles: <NewsArticle>[article()],
      ),
      marksRepository: marks,
      interests: const <Interest>{Interest.technology},
    );

    await tester.tap(find.byKey(const Key('news-influence-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('news-influence-sheet')), findsOneWidget);
    expect(find.text('Why this feed'), findsOneWidget);
    expect(find.text('+1 / -0'), findsOneWidget);

    await tester.tap(find.byKey(const Key('news-reset-adaptation')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('news-reset-confirm')));
    await tester.pumpAndSettle();

    expect(marks.marks, isEmpty);
    expect(marks.clearCalls, 1);
    expect(find.text('No marks yet'), findsOneWidget);
  });

  testWidgets('cancelling adaptation reset keeps marks', (tester) async {
    final marks = FakeNewsMarksRepository(
      marks: <NewsMark>[
        NewsMark(
          articleId: 'article-1',
          signal: NewsSignal.like,
          categories: const <String>['technology'],
          createdAt: DateTime.utc(2026, 12, 11, 11),
        ),
      ],
    );
    await pumpNews(
      tester,
      repository: FakeNewsRepository(
        articles: <NewsArticle>[article()],
      ),
      marksRepository: marks,
      interests: const <Interest>{Interest.technology},
    );

    await tester.tap(find.byKey(const Key('news-influence-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('news-reset-adaptation')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(marks.marks, hasLength(1));
    expect(marks.clearCalls, 0);
  });

  testWidgets('paginates from 20 to the second page of 40', (tester) async {
    final repository = FakeNewsRepository(
      articles: <NewsArticle>[
        for (var index = 0; index < 40; index++)
          article(id: 'article-$index', title: 'Headline $index'),
      ],
    );

    await pumpNews(tester, repository: repository);

    ListView listView() => tester.widget<ListView>(
      find.byKey(const Key('news-list')),
    );
    SliverChildBuilderDelegate delegate() =>
        listView().childrenDelegate as SliverChildBuilderDelegate;
    int itemCount() => (delegate().estimatedChildCount! + 1) ~/ 2;

    expect(itemCount(), 20);
    expect(find.byKey(const Key('news-scroll-arrow')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('news-scroll-arrow')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('news-scroll-arrow')));
    await tester.pumpAndSettle();

    expect(itemCount(), 40);
  });

  testWidgets('does not overflow at narrow and wide sizes', (tester) async {
    for (final width in <double>[360, 900, 1440]) {
      await tester.binding.setSurfaceSize(Size(width, 900));
      await pumpNews(
        tester,
        repository: FakeNewsRepository(
          articles: <NewsArticle>[article()],
          caches: <String, NewsFeed>{
            'en': NewsFeed(
              locale: 'en',
              fetchedAt: DateTime.utc(2026, 12, 11, 11, 55),
              articles: <NewsArticle>[article()],
            ),
          },
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('news-tile')), findsOneWidget);
    }
    await tester.binding.setSurfaceSize(null);
  });
}
