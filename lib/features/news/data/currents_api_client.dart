import 'package:day_board/core/config/app_config.dart';
import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/network/json_http_client.dart';
import 'package:day_board/core/utils/stable_hash.dart';
import 'package:day_board/features/news/domain/news_article.dart';
import 'package:fpdart/fpdart.dart';

final class CurrentsApiClient {
  const CurrentsApiClient({
    required this.httpClient,
    required this.config,
  });

  final JsonHttpClient httpClient;
  final AppConfig config;

  Future<Either<AppFailure, List<NewsArticle>>> fetch({
    required String language,
    Set<String> categories = const <String>{},
  }) async {
    if (!config.hasCurrentsKey) {
      return const Left<AppFailure, List<NewsArticle>>(
        UnauthorizedFailure(),
      );
    }

    final base = Uri.parse('${config.currentsBaseUrl}/latest-news');
    final query = <String, String>{
      'language': language,
      'page_size': '${config.newsPageSize}',
    };
    if (categories.isNotEmpty) {
      query['category'] = categories.join(',');
    }
    final uri = base.replace(queryParameters: query);

    final result = await httpClient.getJson(
      uri,
      headers: <String, String>{
        'Authorization': 'Bearer ${config.currentsApiKey}',
      },
      timeout: config.requestTimeout,
    );

    return result.fold<Either<AppFailure, List<NewsArticle>>>(
      (failure) => Left<AppFailure, List<NewsArticle>>(failure),
      (data) {
        if (data['status'] == 'error') {
          return Left<AppFailure, List<NewsArticle>>(
            const UnavailableFailure(),
          );
        }
        final rawNews = data['news'];
        if (rawNews is! List) {
          return Left<AppFailure, List<NewsArticle>>(
            UnavailableFailure(
              cause: StateError('Expected a news list, got ${rawNews.runtimeType}'),
            ),
          );
        }

        final articles = <NewsArticle>[];
        for (final rawArticle in rawNews) {
          if (rawArticle is! Map) {
            continue;
          }
          final article = _mapArticle(
            Map<String, dynamic>.from(rawArticle),
            requestedLanguage: language,
          );
          if (article != null) {
            articles.add(article);
          }
        }
        return Right<AppFailure, List<NewsArticle>>(articles);
      },
    );
  }

  NewsArticle? _mapArticle(
    Map<String, dynamic> json, {
    required String requestedLanguage,
  }) {
    final title = json['title'];
    final url = json['url'];
    if (title is! String ||
        title.trim().isEmpty ||
        url is! String ||
        url.trim().isEmpty) {
      return null;
    }

    final uri = Uri.tryParse(url);
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
      return null;
    }

    final published = json['published'];
    final publishedAt = published is String
        ? parseCurrentsPublished(published)
        : null;
    if (publishedAt == null) {
      return null;
    }

    final rawId = json['id'];
    final id = rawId is String && rawId.trim().isNotEmpty
        ? rawId
        : 'url-${stableHash(url)}';

    final description = json['description'];
    final image = json['image'];
    final rawCategories = json['category'];
    final categories = rawCategories is List
        ? rawCategories.whereType<String>().toList()
        : const <String>[];

    return NewsArticle(
      id: id,
      title: title.trim(),
      url: url.trim(),
      source: _sourceOf(json, uri),
      publishedAt: publishedAt,
      language: json['language'] is String
          ? json['language'] as String
          : requestedLanguage,
      description: description is String && description.trim().isNotEmpty
          ? description.trim()
          : null,
      imageUrl: image is String && image.trim().isNotEmpty ? image.trim() : null,
      categories: categories,
    );
  }

  String _sourceOf(Map<String, dynamic> json, Uri url) {
    final author = json['author'];
    if (author is String && author.trim().isNotEmpty) {
      return author.trim();
    }
    return url.host.isNotEmpty ? url.host : 'Currents';
  }
}

DateTime? parseCurrentsPublished(String value) {
  final normalized = value
      .replaceFirst(' ', 'T')
      .replaceFirstMapped(
        RegExp(r' ([+-]\d{2})(\d{2})$'),
        (match) => '${match.group(1)}:${match.group(2)}',
      );
  return DateTime.tryParse(normalized)?.toUtc();
}
