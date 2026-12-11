import 'package:day_board/features/news/domain/news_article.dart';
import 'package:day_board/features/news/domain/news_feed.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final published = DateTime.utc(2026, 12, 11, 10, 30);
  final article = NewsArticle(
    id: 'article-1',
    title: 'Заголовок',
    url: 'https://example.com/news/1',
    source: 'example.com',
    publishedAt: published,
    language: 'ru',
    description: 'Описание',
    imageUrl: 'https://example.com/1.jpg',
    categories: const <String>['technology'],
  );

  test('news article round-trips through JSON', () {
    expect(NewsArticle.fromJson(article.toJson()), article);
  });

  test('news article accepts missing optional fields', () {
    final restored = NewsArticle.fromJson(<String, dynamic>{
      'id': 'id',
      'title': 'Title',
      'url': 'https://example.com',
      'source': 'example.com',
      'publishedAt': published.toIso8601String(),
      'language': 'en',
      'description': null,
      'imageUrl': null,
      'categories': <String>[],
    });

    expect(restored.description, isNull);
    expect(restored.imageUrl, isNull);
    expect(restored.categories, isEmpty);
  });

  test('rejects malformed articles', () {
    expect(
      () => NewsArticle.fromJson(<String, dynamic>{'id': 'id'}),
      throwsFormatException,
    );
    expect(
      () => NewsArticle.fromJson(<String, dynamic>{
        'id': 'id',
        'title': 'Title',
        'url': 'https://example.com',
        'source': 'example.com',
        'publishedAt': 'not-a-date',
        'language': 'en',
        'categories': <String>[],
      }),
      throwsFormatException,
    );
  });

  test('checks URL safety', () {
    expect(article.hasSafeUrl, isTrue);
    expect(
      article.copyWith(url: 'javascript:alert(1)').hasSafeUrl,
      isFalse,
    );
    expect(article.copyWith(url: 'not a url').hasSafeUrl, isFalse);
  });

  group('NewsFeed', () {
    NewsFeed feed({DateTime? fetchedAt, bool partial = false}) {
      return NewsFeed(
        locale: 'ru',
        fetchedAt: fetchedAt ?? published,
        articles: <NewsArticle>[article],
        partial: partial,
      );
    }

    test('round-trips through JSON', () {
      expect(NewsFeed.fromJson(feed().toJson()), feed());
    });

    test('skips malformed cached articles', () {
      final json = feed().toJson();
      json['articles'] = <Object?>[
        article.toJson(),
        <String, dynamic>{'id': 'broken'},
      ];

      final restored = NewsFeed.fromJson(json);
      expect(restored.articles, <NewsArticle>[article]);
    });

    test('detects stale feeds', () {
      final value = feed(fetchedAt: DateTime.utc(2026, 12, 11, 10));

      expect(
        value.isStale(
          DateTime.utc(2026, 12, 11, 10, 14),
          const Duration(minutes: 15),
        ),
        isFalse,
      );
      expect(
        value.isStale(
          DateTime.utc(2026, 12, 11, 10, 15),
          const Duration(minutes: 15),
        ),
        isTrue,
      );
    });
  });
}
