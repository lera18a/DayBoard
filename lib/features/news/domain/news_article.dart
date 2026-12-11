import 'package:flutter/foundation.dart';

@immutable
final class NewsArticle {
  const NewsArticle({
    required this.id,
    required this.title,
    required this.url,
    required this.source,
    required this.publishedAt,
    required this.language,
    this.description,
    this.imageUrl,
    this.categories = const <String>[],
  });

  final String id;
  final String title;
  final String url;
  final String source;
  final DateTime publishedAt;
  final String language;
  final String? description;
  final String? imageUrl;
  final List<String> categories;

  bool get hasSafeUrl {
    final uri = Uri.tryParse(url);
    return uri != null && (uri.scheme == 'http' || uri.scheme == 'https');
  }

  NewsArticle copyWith({
    String? id,
    String? title,
    String? url,
    String? source,
    DateTime? publishedAt,
    String? language,
    String? description,
    String? imageUrl,
    List<String>? categories,
  }) {
    return NewsArticle(
      id: id ?? this.id,
      title: title ?? this.title,
      url: url ?? this.url,
      source: source ?? this.source,
      publishedAt: publishedAt ?? this.publishedAt,
      language: language ?? this.language,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      categories: categories ?? this.categories,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'url': url,
      'source': source,
      'publishedAt': publishedAt.toUtc().toIso8601String(),
      'language': language,
      'description': description,
      'imageUrl': imageUrl,
      'categories': categories,
    };
  }

  factory NewsArticle.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final url = json['url'];
    final source = json['source'];
    final publishedAt = json['publishedAt'];
    final language = json['language'];
    final description = json['description'];
    final imageUrl = json['imageUrl'];
    final categories = json['categories'];

    if (id is! String ||
        id.isEmpty ||
        title is! String ||
        title.trim().isEmpty ||
        url is! String ||
        source is! String ||
        publishedAt is! String ||
        language is! String ||
        (description != null && description is! String) ||
        (imageUrl != null && imageUrl is! String) ||
        categories is! List) {
      throw const FormatException('Invalid news article');
    }

    final parsedDate = DateTime.tryParse(publishedAt);
    if (parsedDate == null) {
      throw const FormatException('Invalid publication date');
    }

    return NewsArticle(
      id: id,
      title: title,
      url: url,
      source: source,
      publishedAt: parsedDate.toUtc(),
      language: language,
      description: description as String?,
      imageUrl: imageUrl as String?,
      categories: categories.whereType<String>().toList(),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is NewsArticle &&
        other.id == id &&
        other.title == title &&
        other.url == url &&
        other.source == source &&
        other.publishedAt == publishedAt &&
        other.language == language &&
        other.description == description &&
        other.imageUrl == imageUrl &&
        listEquals(other.categories, categories);
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    url,
    source,
    publishedAt,
    language,
    description,
    imageUrl,
    Object.hashAll(categories),
  );

  @override
  String toString() => 'NewsArticle($id, $title)';
}
