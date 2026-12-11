import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/features/news/domain/news_feed.dart';
import 'package:fpdart/fpdart.dart';

abstract interface class NewsRepository {
  Future<Either<AppFailure, NewsFeed?>> readCache(String locale);

  Future<Either<AppFailure, Unit>> writeCache(NewsFeed feed);

  Future<Either<AppFailure, NewsFeed>> fetchFeed({
    required String locale,
    Set<String> categories = const <String>{},
    required DateTime now,
  });
}
