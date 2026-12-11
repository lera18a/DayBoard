import 'package:flutter/foundation.dart';

enum NewsSignal { like, dislike }

@immutable
final class NewsMark {
  const NewsMark({
    required this.articleId,
    required this.signal,
    required this.categories,
    required this.createdAt,
  });

  final String articleId;
  final NewsSignal signal;
  final List<String> categories;
  final DateTime createdAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'articleId': articleId,
      'signal': signal.name,
      'categories': categories,
      'createdAt': createdAt.toUtc().toIso8601String(),
    };
  }

  factory NewsMark.fromJson(Map<String, dynamic> json) {
    final articleId = json['articleId'];
    final signal = json['signal'];
    final categories = json['categories'];
    final createdAt = json['createdAt'];
    if (articleId is! String ||
        articleId.isEmpty ||
        signal is! String ||
        categories is! List ||
        createdAt is! String) {
      throw const FormatException('Invalid news mark');
    }

    final parsedSignal = switch (signal) {
      'like' => NewsSignal.like,
      'dislike' => NewsSignal.dislike,
      _ => null,
    };
    final parsedDate = DateTime.tryParse(createdAt);
    if (parsedSignal == null || parsedDate == null) {
      throw const FormatException('Invalid news mark');
    }

    return NewsMark(
      articleId: articleId,
      signal: parsedSignal,
      categories: categories.whereType<String>().toList(),
      createdAt: parsedDate.toUtc(),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is NewsMark &&
        other.articleId == articleId &&
        other.signal == signal &&
        listEquals(other.categories, categories) &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hash(
    articleId,
    signal,
    Object.hashAll(categories),
    createdAt,
  );
}
