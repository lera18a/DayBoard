import 'package:day_board/core/domain/interest.dart';
import 'package:day_board/features/news/domain/news_article.dart';
import 'package:day_board/features/news/domain/news_mark.dart';
import 'package:day_board/features/news/domain/news_ranking.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 11, 12);

  NewsArticle article({
    required String id,
    List<String> categories = const <String>['technology'],
    DateTime? publishedAt,
    String title = 'Title',
  }) {
    return NewsArticle(
      id: id,
      title: title,
      url: 'https://example.com/$id',
      source: 'example.com',
      publishedAt: publishedAt ?? now,
      language: 'ru',
      categories: categories,
    );
  }

  NewsMark mark({
    required String articleId,
    required NewsSignal signal,
    List<String> categories = const <String>['technology'],
    DateTime? at,
  }) {
    return NewsMark(
      articleId: articleId,
      signal: signal,
      categories: categories,
      createdAt: at ?? now,
    );
  }

  test('interest match ranks an article above otherwise equal news', () {
    final uninteresting = article(id: 'b', categories: <String>['sports']);
    final interesting = article(id: 'a', categories: <String>['technology']);

    final ranking = NewsRanker.rank(
      articles: <NewsArticle>[uninteresting, interesting],
      interests: const <Interest>{Interest.technology},
      marks: const <NewsMark>[],
      now: now,
    );

    expect(ranking.articles.first.article.id, 'a');
    expect(ranking.articles.first.score, 60);
    expect(
      ranking.articles.first.reasons.map((reason) => reason.type),
      contains(NewsReasonType.interest),
    );
  });

  test('liked categories raise the score and explain it', () {
    final liked = article(id: 'sport', categories: <String>['sports']);
    final other = article(id: 'tech', categories: <String>['technology']);
    final marks = <NewsMark>[
      mark(
        articleId: 'old-1',
        signal: NewsSignal.like,
        categories: <String>['sports'],
      ),
      mark(
        articleId: 'old-2',
        signal: NewsSignal.like,
        categories: <String>['sports'],
      ),
      mark(
        articleId: 'old-3',
        signal: NewsSignal.like,
        categories: <String>['sports'],
      ),
    ];

    final ranking = NewsRanker.rank(
      articles: <NewsArticle>[other, liked],
      interests: const <Interest>{},
      marks: marks,
      now: now,
    );

    expect(ranking.articles.first.article.id, 'sport');
    expect(
      ranking.articles.first.reasons.map((reason) => reason.type),
      contains(NewsReasonType.likedCategory),
    );
    expect(ranking.summary.likesByInterest[Interest.sports], 3);
  });

  test('disliked categories lower the score', () {
    final disliked = article(id: 'sport', categories: <String>['sports']);
    final other = article(id: 'tech', categories: <String>['technology']);
    final marks = <NewsMark>[
      mark(
        articleId: 'old-1',
        signal: NewsSignal.dislike,
        categories: <String>['sports'],
      ),
      mark(
        articleId: 'old-2',
        signal: NewsSignal.dislike,
        categories: <String>['sports'],
      ),
      mark(
        articleId: 'old-3',
        signal: NewsSignal.dislike,
        categories: <String>['sports'],
      ),
    ];

    final ranking = NewsRanker.rank(
      articles: <NewsArticle>[disliked, other],
      interests: const <Interest>{},
      marks: marks,
      now: now,
    );

    expect(ranking.articles.first.article.id, 'tech');
    expect(
      ranking.articles.last.reasons.map((reason) => reason.type),
      contains(NewsReasonType.dislikedCategory),
    );
  });

  test('direct marks affect score and add a reason', () {
    final liked = article(id: 'liked');
    final disliked = article(id: 'disliked');

    final ranking = NewsRanker.rank(
      articles: <NewsArticle>[disliked, liked],
      interests: const <Interest>{},
      marks: <NewsMark>[
        mark(articleId: 'liked', signal: NewsSignal.like),
        mark(articleId: 'disliked', signal: NewsSignal.dislike),
      ],
      now: now,
    );

    expect(ranking.articles.first.article.id, 'liked');
    expect(
      ranking.articles.first.reasons.map((reason) => reason.type),
      contains(NewsReasonType.markedLike),
    );
    expect(
      ranking.articles.last.reasons.map((reason) => reason.type),
      contains(NewsReasonType.markedDislike),
    );
  });

  test('newer articles beat older ones when other factors are equal', () {
    final older = article(
      id: 'older',
      publishedAt: now.subtract(const Duration(hours: 48)),
    );
    final newer = article(
      id: 'newer',
      publishedAt: now.subtract(const Duration(hours: 2)),
    );

    final ranking = NewsRanker.rank(
      articles: <NewsArticle>[older, newer],
      interests: const <Interest>{},
      marks: const <NewsMark>[],
      now: now,
    );

    expect(ranking.articles.first.article.id, 'newer');
  });

  test('every article has at least one reason', () {
    final ranking = NewsRanker.rank(
      articles: <NewsArticle>[
        article(id: 'fresh', publishedAt: now),
        article(
          id: 'old',
          categories: const <String>['general'],
          publishedAt: now.subtract(const Duration(days: 5)),
        ),
      ],
      interests: const <Interest>{},
      marks: const <NewsMark>[],
      now: now,
    );

    for (final ranked in ranking.articles) {
      expect(ranked.reasons, isNotEmpty);
    }
    expect(
      ranking.articles
          .firstWhere((ranked) => ranked.article.id == 'fresh')
          .reasons
          .map((reason) => reason.type),
      contains(NewsReasonType.fresh),
    );
    expect(
      ranking.articles
          .firstWhere((ranked) => ranked.article.id == 'old')
          .reasons
          .map((reason) => reason.type),
      contains(NewsReasonType.published),
    );
  });

  test('caps one category in the top ten when alternatives exist', () {
    final articles = <NewsArticle>[
      for (var index = 0; index < 6; index++)
        article(id: 'tech-$index', categories: const <String>['technology']),
      for (var index = 0; index < 4; index++)
        article(
          id: 'sport-$index',
          categories: const <String>['sports'],
          publishedAt: now.subtract(const Duration(hours: 1)),
        ),
      for (var index = 0; index < 4; index++)
        article(
          id: 'science-$index',
          categories: const <String>['science'],
          publishedAt: now.subtract(const Duration(hours: 2)),
        ),
    ];

    final ranking = NewsRanker.rank(
      articles: articles,
      interests: const <Interest>{},
      marks: const <NewsMark>[],
      now: now,
    );

    final topTen = ranking.articles.take(10).toList();
    final byCategory = <String, int>{};
    for (final ranked in topTen) {
      byCategory[ranked.primaryCategory] =
          (byCategory[ranked.primaryCategory] ?? 0) + 1;
    }

    expect(byCategory['technology'], lessThanOrEqualTo(4));
    expect(byCategory.length, greaterThanOrEqualTo(3));
  });

  test('is deterministic and reports movement', () {
    final first = article(
      id: 'a',
      publishedAt: now,
    );
    final second = article(
      id: 'b',
      categories: const <String>['sports'],
      publishedAt: now.subtract(const Duration(hours: 1)),
    );

    final ranking = NewsRanker.rank(
      articles: <NewsArticle>[second, first],
      interests: const <Interest>{},
      marks: const <NewsMark>[],
      now: now,
      previousRanks: <String, int>{'a': 2, 'b': 1},
    );

    expect(
      ranking.articles.map((ranked) => ranked.article.id),
      <String>['a', 'b'],
    );
    expect(ranking.articles.first.movement, 1);
    expect(ranking.articles.last.movement, -1);

    final again = NewsRanker.rank(
      articles: <NewsArticle>[first, second],
      interests: const <Interest>{},
      marks: const <NewsMark>[],
      now: now,
    );
    expect(
      again.articles.map((ranked) => ranked.article.id),
      <String>['a', 'b'],
    );
  });

  test('counts a multi-category mark once per interest', () {
    final ranking = NewsRanker.rank(
      articles: <NewsArticle>[article(id: 'a')],
      interests: const <Interest>{},
      marks: <NewsMark>[
        mark(
          articleId: 'a',
          signal: NewsSignal.like,
          categories: const <String>['technology', 'programming'],
        ),
      ],
      now: now,
    );

    expect(ranking.summary.likesByInterest[Interest.technology], 1);
    expect(ranking.summary.totalMarks, 1);
  });

  test('maps Currents categories to interests', () {
    expect(
      Interest.fromCurrentsCategory('programming'),
      Interest.technology,
    );
    expect(Interest.fromCurrentsCategory('game'), Interest.gaming);
    expect(Interest.fromCurrentsCategory('regional'), Interest.world);
    expect(Interest.fromCurrentsCategory('academia'), Interest.science);
    expect(Interest.fromCurrentsCategory('general'), isNull);
    expect(Interest.fromCurrentsCategory('opinion'), isNull);
  });
}
