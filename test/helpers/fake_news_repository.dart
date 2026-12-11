import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/features/news/domain/news_article.dart';
import 'package:day_board/features/news/domain/news_feed.dart';
import 'package:day_board/features/news/domain/news_repository.dart';
import 'package:fpdart/fpdart.dart';

final class FakeNewsRepository implements NewsRepository {
  FakeNewsRepository({
    this.articles = const <NewsArticle>[],
    this.partial = false,
    Map<String, NewsFeed>? caches,
  }) : caches = caches ?? <String, NewsFeed>{};

  List<NewsArticle> articles;
  bool partial;
  final Map<String, NewsFeed> caches;
  AppFailure? readFailure;
  AppFailure? writeFailure;
  AppFailure? fetchFailure;
  int readCalls = 0;
  int writeCalls = 0;
  int fetchCalls = 0;
  String? lastLocale;
  Set<String> lastCategories = const <String>{};

  @override
  Future<Either<AppFailure, NewsFeed?>> readCache(String locale) async {
    readCalls += 1;
    final failure = readFailure;
    if (failure != null) {
      return Left<AppFailure, NewsFeed?>(failure);
    }
    return Right<AppFailure, NewsFeed?>(caches[locale]);
  }

  @override
  Future<Either<AppFailure, Unit>> writeCache(NewsFeed feed) async {
    writeCalls += 1;
    final failure = writeFailure;
    if (failure != null) {
      return Left<AppFailure, Unit>(failure);
    }
    caches[feed.locale] = feed;
    return const Right<AppFailure, Unit>(unit);
  }

  @override
  Future<Either<AppFailure, NewsFeed>> fetchFeed({
    required String locale,
    Set<String> categories = const <String>{},
    required DateTime now,
  }) async {
    fetchCalls += 1;
    lastLocale = locale;
    lastCategories = Set<String>.of(categories);
    final failure = fetchFailure;
    if (failure != null) {
      return Left<AppFailure, NewsFeed>(failure);
    }
    return Right<AppFailure, NewsFeed>(
      NewsFeed(
        locale: locale,
        fetchedAt: now.toUtc(),
        articles: articles,
        partial: partial,
      ),
    );
  }
}
