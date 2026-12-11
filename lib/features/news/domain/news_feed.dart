import 'package:day_board/features/news/domain/news_article.dart';
import 'package:flutter/foundation.dart';

@immutable
final class NewsFeed {
  NewsFeed({
    required this.locale,
    required this.fetchedAt,
    required List<NewsArticle> articles,
    this.partial = false,
  }) : articles = List<NewsArticle>.unmodifiable(articles);

  final String locale;
  final DateTime fetchedAt;
  final List<NewsArticle> articles;
  final bool partial;

  bool isStale(DateTime now, Duration ttl) {
    return now.toUtc().difference(fetchedAt.toUtc()) >= ttl;
  }

  NewsFeed copyWith({
    String? locale,
    DateTime? fetchedAt,
    List<NewsArticle>? articles,
    bool? partial,
  }) {
    return NewsFeed(
      locale: locale ?? this.locale,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      articles: articles ?? this.articles,
      partial: partial ?? this.partial,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'locale': locale,
      'fetchedAt': fetchedAt.toUtc().toIso8601String(),
      'partial': partial,
      'articles': articles.map((article) => article.toJson()).toList(),
    };
  }

  factory NewsFeed.fromJson(Map<String, dynamic> json) {
    final locale = json['locale'];
    final fetchedAt = json['fetchedAt'];
    final partial = json['partial'];
    final rawArticles = json['articles'];
    if (locale is! String ||
        fetchedAt is! String ||
        partial is! bool ||
        rawArticles is! List) {
      throw const FormatException('Invalid news feed');
    }

    final parsedDate = DateTime.tryParse(fetchedAt);
    if (parsedDate == null) {
      throw const FormatException('Invalid feed date');
    }

    final articles = <NewsArticle>[];
    for (final rawArticle in rawArticles) {
      if (rawArticle is! Map) {
        continue;
      }
      try {
        articles.add(
          NewsArticle.fromJson(Map<String, dynamic>.from(rawArticle)),
        );
      } on FormatException {
        // Skip one malformed article and keep the rest of the cache.
      }
    }

    return NewsFeed(
      locale: locale,
      fetchedAt: parsedDate.toUtc(),
      articles: articles,
      partial: partial,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is NewsFeed &&
        other.locale == locale &&
        other.fetchedAt == fetchedAt &&
        other.partial == partial &&
        listEquals(other.articles, articles);
  }

  @override
  int get hashCode => Object.hash(
    locale,
    fetchedAt,
    partial,
    Object.hashAll(articles),
  );
}
