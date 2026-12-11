import 'package:day_board/core/config/app_config.dart';
import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/features/news/data/currents_api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import '../../../helpers/fake_json_http_client.dart';

Map<String, dynamic> articleJson({
  String id = 'article-1',
  String title = 'Title',
  String url = 'https://example.com/news/1',
  String? author = 'example.com',
  String? description = 'Description',
  String? image = 'https://example.com/1.jpg',
  String published = '2026-12-11 10:30:00 +0000',
  List<String> categories = const <String>['technology'],
}) {
  return <String, dynamic>{
    'id': id,
    'title': title,
    'url': url,
    'author': author,
    'description': description,
    'image': image,
    'published': published,
    'language': 'ru',
    'category': categories,
  };
}

void main() {
  const config = AppConfig(
    currentsApiKey: 'news-key',
    vedikaApiKey: 'vedika-key',
    currentsBaseUrl: 'https://api.currentsapi.services/v1',
    newsPageSize: 20,
  );

  test('builds the request and parses articles', () async {
    final http = FakeJsonHttpClient((uri, headers) async {
      return Right<AppFailure, Map<String, dynamic>>(<String, dynamic>{
        'status': 'ok',
        'news': <Map<String, dynamic>>[articleJson()],
      });
    });
    final client = CurrentsApiClient(httpClient: http, config: config);

    final result = await client.fetch(language: 'ru');

    expect(http.lastUri?.path, '/v1/latest-news');
    expect(http.lastUri?.queryParameters['language'], 'ru');
    expect(http.lastUri?.queryParameters['page_size'], '20');
    expect(http.lastUri?.queryParameters.containsKey('category'), isFalse);
    expect(http.lastHeaders?['Authorization'], 'Bearer news-key');

    result.fold(
      (failure) => fail('Expected success, got $failure'),
      (articles) {
        final article = articles.single;
        expect(article.title, 'Title');
        expect(article.source, 'example.com');
        expect(article.publishedAt, DateTime.utc(2026, 12, 11, 10, 30));
        expect(article.categories, <String>['technology']);
        expect(article.description, 'Description');
        expect(article.imageUrl, 'https://example.com/1.jpg');
      },
    );
  });

  test('passes categories and falls back to the URL host as source', () async {
    final http = FakeJsonHttpClient((uri, headers) async {
      return Right<AppFailure, Map<String, dynamic>>(<String, dynamic>{
        'status': 'ok',
        'news': <Map<String, dynamic>>[
          articleJson(author: null, description: null, image: null),
        ],
      });
    });
    final client = CurrentsApiClient(httpClient: http, config: config);

    final result = await client.fetch(
      language: 'en',
      categories: const <String>{'technology', 'science'},
    );

    expect(http.lastUri?.queryParameters['language'], 'en');
    expect(
      http.lastUri?.queryParameters['category'],
      'technology,science',
    );

    result.fold(
      (failure) => fail('Expected success, got $failure'),
      (articles) {
        final article = articles.single;
        expect(article.source, 'example.com');
        expect(article.description, isNull);
        expect(article.imageUrl, isNull);
        expect(article.language, 'ru');
      },
    );
  });

  test('skips malformed articles and keeps valid ones', () async {
    final http = FakeJsonHttpClient((uri, headers) async {
      return Right<AppFailure, Map<String, dynamic>>(<String, dynamic>{
        'status': 'ok',
        'news': <Object?>[
          articleJson(id: 'good'),
          <String, dynamic>{'id': 'no-url', 'title': 'No URL'},
          articleJson(id: 'bad-url', url: 'javascript:alert(1)'),
          articleJson(id: 'bad-date', published: 'not-a-date'),
        ],
      });
    });
    final client = CurrentsApiClient(httpClient: http, config: config);

    final result = await client.fetch(language: 'ru');

    result.fold(
      (failure) => fail('Expected success, got $failure'),
      (articles) => expect(
        articles.map((article) => article.id),
        <String>['good'],
      ),
    );
  });

  test('derives an id from the URL when the API omits it', () async {
    final http = FakeJsonHttpClient((uri, headers) async {
      final json = articleJson();
      json.remove('id');
      return Right<AppFailure, Map<String, dynamic>>(<String, dynamic>{
        'status': 'ok',
        'news': <Map<String, dynamic>>[json],
      });
    });
    final client = CurrentsApiClient(httpClient: http, config: config);

    final result = await client.fetch(language: 'ru');

    result.fold(
      (failure) => fail('Expected success, got $failure'),
      (articles) => expect(articles.single.id, startsWith('url-')),
    );
  });

  test('does not request without a key', () async {
    final http = FakeJsonHttpClient((uri, headers) async {
      fail('The HTTP client must not be called');
    });
    const noKeyConfig = AppConfig(currentsApiKey: '', vedikaApiKey: '');
    final client = CurrentsApiClient(httpClient: http, config: noKeyConfig);

    final result = await client.fetch(language: 'ru');

    result.fold(
      (failure) => expect(failure, isA<UnauthorizedFailure>()),
      (articles) => fail('Expected failure, got $articles'),
    );
    expect(http.calls, 0);
  });

  test('maps transport failures and API error status', () async {
    final failing = FakeJsonHttpClient((uri, headers) async {
      return const Left<AppFailure, Map<String, dynamic>>(
        NetworkFailure(),
      );
    });
    final failingClient = CurrentsApiClient(
      httpClient: failing,
      config: config,
    );

    (await failingClient.fetch(language: 'ru')).fold(
      (failure) => expect(failure, isA<NetworkFailure>()),
      (articles) => fail('Expected failure, got $articles'),
    );

    final errorStatus = FakeJsonHttpClient((uri, headers) async {
      return Right<AppFailure, Map<String, dynamic>>(<String, dynamic>{
        'status': 'error',
      });
    });
    final errorClient = CurrentsApiClient(
      httpClient: errorStatus,
      config: config,
    );

    (await errorClient.fetch(language: 'ru')).fold(
      (failure) => expect(failure, isA<UnavailableFailure>()),
      (articles) => fail('Expected failure, got $articles'),
    );
  });

  test('parses Currents publication timestamps as UTC', () {
    expect(
      parseCurrentsPublished('2026-09-07 14:22:08 +0000'),
      DateTime.utc(2026, 9, 7, 14, 22, 8),
    );
    expect(parseCurrentsPublished('not-a-date'), isNull);
  });
}
