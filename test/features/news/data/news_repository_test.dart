import 'package:day_board/core/config/app_config.dart';
import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/storage/versioned_document.dart';
import 'package:day_board/features/news/data/currents_api_client.dart';
import 'package:day_board/features/news/data/news_repository_impl.dart';
import 'package:day_board/features/news/domain/news_article.dart';
import 'package:day_board/features/news/domain/news_feed.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import '../../../helpers/fake_json_http_client.dart';
import '../../../helpers/in_memory_key_value_store.dart';

Map<String, dynamic> rawArticle({
  required String id,
  required String title,
  required String url,
  required String published,
}) {
  return <String, dynamic>{
    'id': id,
    'title': title,
    'url': url,
    'author': 'example.com',
    'description': null,
    'image': null,
    'published': published,
    'language': 'ru',
    'category': <String>['technology'],
  };
}

void main() {
  const config = AppConfig(
    currentsApiKey: 'key',
    vedikaApiKey: '',
  );
  final now = DateTime.utc(2026, 12, 11, 12);
  final article = NewsArticle(
    id: 'article-1',
    title: 'Title',
    url: 'https://example.com/1',
    source: 'example.com',
    publishedAt: now,
    language: 'ru',
  );

  group('LocalNewsCache', () {
    test('returns null when nothing is stored', () async {
      final cache = LocalNewsCache(
        VersionedDocumentStore(InMemoryKeyValueStore()),
      );

      final result = await cache.read('ru');
      result.fold(
        (failure) => fail('Expected success, got $failure'),
        (feed) => expect(feed, isNull),
      );
    });

    test('keeps separate caches for locales', () async {
      final cache = LocalNewsCache(
        VersionedDocumentStore(InMemoryKeyValueStore()),
      );
      final ruFeed = NewsFeed(
        locale: 'ru',
        fetchedAt: now,
        articles: <NewsArticle>[article],
      );
      final enFeed = NewsFeed(
        locale: 'en',
        fetchedAt: now,
        articles: const <NewsArticle>[],
      );

      expect((await cache.write(ruFeed)).isRight(), isTrue);
      expect((await cache.write(enFeed)).isRight(), isTrue);

      final ru = await cache.read('ru');
      final en = await cache.read('en');
      ru.fold(
        (failure) => fail('Expected success, got $failure'),
        (feed) => expect(feed, ruFeed),
      );
      en.fold(
        (failure) => fail('Expected success, got $failure'),
        (feed) => expect(feed, enFeed),
      );
    });

    test('ignores a corrupt cached feed', () async {
      final cache = LocalNewsCache(
        VersionedDocumentStore(
          InMemoryKeyValueStore(<String, String>{
            'news-cache-ru': 'not json',
          }),
        ),
      );

      final result = await cache.read('ru');
      result.fold(
        (failure) => fail('Expected success, got $failure'),
        (feed) => expect(feed, isNull),
      );
    });
  });

  group('NewsRepositoryImpl', () {
    test('makes one baseline request without categories', () async {
      final http = FakeJsonHttpClient((uri, headers) async {
        return Right<AppFailure, Map<String, dynamic>>(<String, dynamic>{
          'status': 'ok',
          'news': <Map<String, dynamic>>[
            rawArticle(
              id: 'one',
              title: 'One',
              url: 'https://example.com/1',
              published: '2026-12-11 10:00:00 +0000',
            ),
          ],
        });
      });
      final repository = NewsRepositoryImpl(
        client: CurrentsApiClient(httpClient: http, config: config),
        cache: LocalNewsCache(
          VersionedDocumentStore(InMemoryKeyValueStore()),
        ),
      );

      final result = await repository.fetchFeed(locale: 'ru', now: now);

      expect(http.calls, 1);
      result.fold(
        (failure) => fail('Expected success, got $failure'),
        (feed) {
          expect(feed.articles, hasLength(1));
          expect(feed.partial, isFalse);
        },
      );
    });

    test('merges, deduplicates and sorts two requests', () async {
      final http = FakeJsonHttpClient((uri, headers) async {
        final categories = uri.queryParameters['category'];
        final news = categories == null
            ? <Map<String, dynamic>>[
                rawArticle(
                  id: 'a',
                  title: 'A',
                  url: 'https://example.com/a',
                  published: '2026-12-11 10:00:00 +0000',
                ),
                rawArticle(
                  id: 'b',
                  title: 'B',
                  url: 'https://example.com/b',
                  published: '2026-12-11 11:00:00 +0000',
                ),
              ]
            : <Map<String, dynamic>>[
                rawArticle(
                  id: 'b',
                  title: 'B',
                  url: 'https://example.com/b',
                  published: '2026-12-11 11:00:00 +0000',
                ),
                rawArticle(
                  id: 'c',
                  title: 'C',
                  url: 'https://example.com/c',
                  published: '2026-12-11 09:00:00 +0000',
                ),
              ];
        return Right<AppFailure, Map<String, dynamic>>(<String, dynamic>{
          'status': 'ok',
          'news': news,
        });
      });
      final repository = NewsRepositoryImpl(
        client: CurrentsApiClient(httpClient: http, config: config),
        cache: LocalNewsCache(
          VersionedDocumentStore(InMemoryKeyValueStore()),
        ),
      );

      final result = await repository.fetchFeed(
        locale: 'ru',
        categories: const <String>{'technology'},
        now: now,
      );

      expect(http.calls, 2);
      result.fold(
        (failure) => fail('Expected success, got $failure'),
        (feed) {
          expect(
            feed.articles.map((article) => article.id),
            <String>['b', 'a', 'c'],
          );
          expect(feed.partial, isFalse);
        },
      );
    });

    test('returns a partial feed when one request fails', () async {
      final http = FakeJsonHttpClient((uri, headers) async {
        if (uri.queryParameters.containsKey('category')) {
          return const Left<AppFailure, Map<String, dynamic>>(
            NetworkFailure(),
          );
        }
        return Right<AppFailure, Map<String, dynamic>>(<String, dynamic>{
          'status': 'ok',
          'news': <Map<String, dynamic>>[
            rawArticle(
              id: 'one',
              title: 'One',
              url: 'https://example.com/1',
              published: '2026-12-11 10:00:00 +0000',
            ),
          ],
        });
      });
      final repository = NewsRepositoryImpl(
        client: CurrentsApiClient(httpClient: http, config: config),
        cache: LocalNewsCache(
          VersionedDocumentStore(InMemoryKeyValueStore()),
        ),
      );

      final result = await repository.fetchFeed(
        locale: 'ru',
        categories: const <String>{'technology'},
        now: now,
      );

      result.fold(
        (failure) => fail('Expected success, got $failure'),
        (feed) {
          expect(feed.partial, isTrue);
          expect(feed.articles, hasLength(1));
        },
      );
    });

    test('returns a failure when every request fails', () async {
      final http = FakeJsonHttpClient((uri, headers) async {
        return const Left<AppFailure, Map<String, dynamic>>(
          NetworkFailure(),
        );
      });
      final repository = NewsRepositoryImpl(
        client: CurrentsApiClient(httpClient: http, config: config),
        cache: LocalNewsCache(
          VersionedDocumentStore(InMemoryKeyValueStore()),
        ),
      );

      final result = await repository.fetchFeed(
        locale: 'ru',
        categories: const <String>{'technology'},
        now: now,
      );

      result.fold(
        (failure) => expect(failure, isA<NetworkFailure>()),
        (feed) => fail('Expected failure, got $feed'),
      );
    });
  });
}
