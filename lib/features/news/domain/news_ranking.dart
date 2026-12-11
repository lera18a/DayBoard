import 'package:day_board/core/domain/interest.dart';
import 'package:day_board/features/news/domain/news_article.dart';
import 'package:day_board/features/news/domain/news_mark.dart';
import 'package:flutter/foundation.dart';

enum NewsReasonType {
  interest,
  likedCategory,
  dislikedCategory,
  markedLike,
  markedDislike,
  fresh,
  published,
}

@immutable
final class NewsReason {
  const NewsReason({
    required this.type,
    this.interest,
    this.count,
  });

  final NewsReasonType type;
  final Interest? interest;
  final int? count;
}

@immutable
final class RankedArticle {
  const RankedArticle({
    required this.article,
    required this.score,
    required this.reasons,
    required this.primaryCategory,
    this.previousRank,
    this.movement,
  });

  final NewsArticle article;
  final double score;
  final List<NewsReason> reasons;
  final String primaryCategory;
  final int? previousRank;

  /// Positive means the article moved up.
  final int? movement;
}

@immutable
final class RankingSummary {
  const RankingSummary({
    required this.interests,
    required this.likesByInterest,
    required this.dislikesByInterest,
    required this.totalMarks,
    required this.recencyWindowDays,
    required this.diversityCap,
    this.lastMarkAt,
  });

  final Set<Interest> interests;
  final Map<Interest, int> likesByInterest;
  final Map<Interest, int> dislikesByInterest;
  final int totalMarks;
  final int recencyWindowDays;
  final int diversityCap;
  final DateTime? lastMarkAt;

  bool get hasMarks => totalMarks > 0;
}

@immutable
final class NewsRanking {
  const NewsRanking({required this.articles, required this.summary});

  final List<RankedArticle> articles;
  final RankingSummary summary;
}

abstract final class NewsRanker {
  static const int _recencyWindowDays = 7;
  static const int _diversityCap = 4;

  static NewsRanking rank({
    required List<NewsArticle> articles,
    required Set<Interest> interests,
    required List<NewsMark> marks,
    required DateTime now,
    Map<String, int>? previousRanks,
  }) {
    final markByArticle = <String, NewsMark>{
      for (final mark in marks) mark.articleId: mark,
    };
    final likes = <Interest, int>{};
    final dislikes = <Interest, int>{};

    for (final mark in marks) {
      final markedInterests = <Interest>{};
      for (final category in mark.categories) {
        final interest = Interest.fromCurrentsCategory(category);
        if (interest != null) {
          markedInterests.add(interest);
        }
      }
      for (final interest in markedInterests) {
        if (mark.signal == NewsSignal.like) {
          likes[interest] = (likes[interest] ?? 0) + 1;
        } else {
          dislikes[interest] = (dislikes[interest] ?? 0) + 1;
        }
      }
    }

    final ranked = <RankedArticle>[];
    for (final article in articles) {
      final matched = <Interest>{};
      for (final category in article.categories) {
        final interest = Interest.fromCurrentsCategory(category);
        if (interest != null) {
          matched.add(interest);
        }
      }

      final matchesInterest = matched.any(interests.contains);
      final affinity = _affinity(matched, likes, dislikes);
      final mark = markByArticle[article.id];
      final directMark = switch (mark?.signal) {
        NewsSignal.like => 15,
        NewsSignal.dislike => -25,
        null => 0,
      };
      final recency = _recency(article.publishedAt, now);
      final score =
          (40 * (matchesInterest ? 1 : 0) + 30 * affinity + directMark + 20 * recency)
              .toDouble();
      final roundedScore = (score * 1000000).round() / 1000000;

      final reasons = <NewsReason>[];
      final selectedMatches = matched.where(interests.contains).toList()
        ..sort((first, second) => first.index.compareTo(second.index));
      for (final interest in selectedMatches) {
        reasons.add(NewsReason(type: NewsReasonType.interest, interest: interest));
      }

      final positive = matched
          .where((interest) => (likes[interest] ?? 0) > 0)
          .toList()
        ..sort((first, second) {
          final byCount = (likes[second] ?? 0).compareTo(likes[first] ?? 0);
          return byCount != 0 ? byCount : first.index.compareTo(second.index);
        });
      if (positive.isNotEmpty) {
        reasons.add(
          NewsReason(
            type: NewsReasonType.likedCategory,
            interest: positive.first,
            count: likes[positive.first],
          ),
        );
      }

      final negative = matched
          .where((interest) => (dislikes[interest] ?? 0) > 0)
          .toList()
        ..sort((first, second) {
          final byCount = (dislikes[second] ?? 0).compareTo(
            dislikes[first] ?? 0,
          );
          return byCount != 0 ? byCount : first.index.compareTo(second.index);
        });
      if (negative.isNotEmpty) {
        reasons.add(
          NewsReason(
            type: NewsReasonType.dislikedCategory,
            interest: negative.first,
            count: dislikes[negative.first],
          ),
        );
      }

      if (mark != null) {
        reasons.add(
          NewsReason(
            type: mark.signal == NewsSignal.like
                ? NewsReasonType.markedLike
                : NewsReasonType.markedDislike,
          ),
        );
      }

      final ageHours = now.toUtc().difference(article.publishedAt.toUtc()).inMinutes / 60;
      reasons.add(
        NewsReason(
          type: ageHours <= 8
              ? NewsReasonType.fresh
              : NewsReasonType.published,
        ),
      );

      final primaryCategory = matched.isNotEmpty
          ? matched.first.name
          : article.categories.isNotEmpty
          ? article.categories.first.toLowerCase()
          : 'other';

      ranked.add(
        RankedArticle(
          article: article,
          score: roundedScore,
          reasons: List<NewsReason>.unmodifiable(reasons),
          primaryCategory: primaryCategory,
          previousRank: previousRanks?[article.id],
        ),
      );
    }

    ranked.sort((first, second) {
      final byScore = second.score.compareTo(first.score);
      if (byScore != 0) {
        return byScore;
      }
      final byDate = second.article.publishedAt.compareTo(
        first.article.publishedAt,
      );
      if (byDate != 0) {
        return byDate;
      }
      return first.article.id.compareTo(second.article.id);
    });

    final diversified = _diversify(ranked);
    final withMovement = <RankedArticle>[
      for (var index = 0; index < diversified.length; index++)
        _withMovement(diversified[index], index, previousRanks),
    ];

    final summary = RankingSummary(
      interests: Set<Interest>.unmodifiable(interests),
      likesByInterest: Map<Interest, int>.unmodifiable(likes),
      dislikesByInterest: Map<Interest, int>.unmodifiable(dislikes),
      totalMarks: marks.length,
      recencyWindowDays: _recencyWindowDays,
      diversityCap: _diversityCap,
      lastMarkAt: marks.isEmpty
          ? null
          : marks.map((mark) => mark.createdAt).reduce(
              (first, second) => first.isAfter(second) ? first : second,
            ),
    );

    return NewsRanking(
      articles: List<RankedArticle>.unmodifiable(withMovement),
      summary: summary,
    );
  }

  static double _affinity(
    Set<Interest> matched,
    Map<Interest, int> likes,
    Map<Interest, int> dislikes,
  ) {
    var best = -1.0;
    var hasValue = false;
    for (final interest in matched) {
      final raw = (likes[interest] ?? 0) - (dislikes[interest] ?? 0);
      final value = (raw / 3).clamp(-1.0, 1.0);
      if (!hasValue || value > best) {
        best = value;
        hasValue = true;
      }
    }
    return hasValue ? best : 0;
  }

  static double _recency(DateTime publishedAt, DateTime now) {
    final hours = now.toUtc().difference(publishedAt.toUtc()).inMinutes / 60;
    final value = 1 - hours / (_recencyWindowDays * 24);
    return value.clamp(0.0, 1.0);
  }

  static List<RankedArticle> _diversify(List<RankedArticle> ranked) {
    final result = <RankedArticle>[];
    final deferred = <RankedArticle>[];
    final counts = <String, int>{};

    for (final article in ranked) {
      if (result.length < 10 &&
          (counts[article.primaryCategory] ?? 0) >= _diversityCap) {
        deferred.add(article);
        continue;
      }
      result.add(article);
      counts[article.primaryCategory] =
          (counts[article.primaryCategory] ?? 0) + 1;
    }
    result.addAll(deferred);
    return result;
  }

  static RankedArticle _withMovement(
    RankedArticle article,
    int zeroBasedIndex,
    Map<String, int>? previousRanks,
  ) {
    final previous = previousRanks?[article.article.id];
    if (previous == null) {
      return RankedArticle(
        article: article.article,
        score: article.score,
        reasons: article.reasons,
        primaryCategory: article.primaryCategory,
        previousRank: article.previousRank,
      );
    }
    final currentRank = zeroBasedIndex + 1;
    return RankedArticle(
      article: article.article,
      score: article.score,
      reasons: article.reasons,
      primaryCategory: article.primaryCategory,
      previousRank: previous,
      movement: previous - currentRank,
    );
  }
}
