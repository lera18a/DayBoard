import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/storage/versioned_document.dart';
import 'package:day_board/features/news/data/currents_api_client.dart';
import 'package:day_board/features/news/domain/news_article.dart';
import 'package:day_board/features/news/domain/news_feed.dart';
import 'package:day_board/features/news/domain/news_repository.dart';
import 'package:fpdart/fpdart.dart';

final class LocalNewsCache {
  const LocalNewsCache(this._documents);

  final VersionedDocumentStore _documents;

  String _keyFor(String locale) => 'news-cache-$locale';

  Future<Either<AppFailure, NewsFeed?>> read(String locale) async {
    try {
      final document = await _documents.read(_keyFor(locale));
      if (document == null) {
        return const Right<AppFailure, NewsFeed?>(null);
      }
      return Right<AppFailure, NewsFeed?>(NewsFeed.fromJson(document));
    } on FormatException {
      return const Right<AppFailure, NewsFeed?>(null);
    } on ArgumentError {
      return const Right<AppFailure, NewsFeed?>(null);
    } on Object catch (error, stackTrace) {
      return Left<AppFailure, NewsFeed?>(
        StorageFailure(cause: error, stackTrace: stackTrace),
      );
    }
  }

  Future<Either<AppFailure, Unit>> write(NewsFeed feed) async {
    try {
      await _documents.write(_keyFor(feed.locale), feed.toJson());
      return const Right<AppFailure, Unit>(unit);
    } on Object catch (error, stackTrace) {
      return Left<AppFailure, Unit>(
        StorageFailure(cause: error, stackTrace: stackTrace),
      );
    }
  }
}

final class NewsRepositoryImpl implements NewsRepository {
  const NewsRepositoryImpl({
    required this.client,
    required this.cache,
  });

  final CurrentsApiClient client;
  final LocalNewsCache cache;

  @override
  Future<Either<AppFailure, NewsFeed?>> readCache(String locale) {
    return cache.read(locale);
  }

  @override
  Future<Either<AppFailure, Unit>> writeCache(NewsFeed feed) {
    return cache.write(feed);
  }

  @override
  Future<Either<AppFailure, NewsFeed>> fetchFeed({
    required String locale,
    Set<String> categories = const <String>{},
    required DateTime now,
  }) async {
    final requests = <Future<Either<AppFailure, List<NewsArticle>>>>[
      client.fetch(language: locale),
    ];
    if (categories.isNotEmpty) {
      requests.add(
        client.fetch(language: locale, categories: categories),
      );
    }

    final results = await Future.wait(requests);
    final successes = <List<NewsArticle>>[];
    AppFailure? firstFailure;
    for (final result in results) {
      result.fold(
        (failure) {
          firstFailure ??= failure;
        },
        successes.add,
      );
    }

    if (successes.isEmpty) {
      return Left<AppFailure, NewsFeed>(firstFailure ?? const UnavailableFailure());
    }

    final merged = _mergeArticles(successes);
    return Right<AppFailure, NewsFeed>(
      NewsFeed(
        locale: locale,
        fetchedAt: now.toUtc(),
        articles: merged,
        partial: firstFailure != null,
      ),
    );
  }

  List<NewsArticle> _mergeArticles(List<List<NewsArticle>> groups) {
    final byId = <String, NewsArticle>{};
    final idByUrl = <String, String>{};

    for (final articles in groups) {
      for (final article in articles) {
        final normalizedUrl = article.url.trim().toLowerCase();
        final existingId = byId.containsKey(article.id)
            ? article.id
            : idByUrl[normalizedUrl];
        final existing = existingId == null ? null : byId[existingId];

        if (existing == null) {
          byId[article.id] = article;
          idByUrl[normalizedUrl] = article.id;
          continue;
        }

        byId[existing.id] = existing.copyWith(
          description: existing.description ?? article.description,
          imageUrl: existing.imageUrl ?? article.imageUrl,
          categories: <String>{
            ...existing.categories,
            ...article.categories,
          }.toList(),
        );
      }
    }

    final merged = byId.values.toList()
      ..sort((first, second) {
        final byDate = second.publishedAt.compareTo(first.publishedAt);
        if (byDate != 0) {
          return byDate;
        }
        final byTitle = first.title.toLowerCase().compareTo(
          second.title.toLowerCase(),
        );
        if (byTitle != 0) {
          return byTitle;
        }
        return first.id.compareTo(second.id);
      });
    return merged;
  }
}
