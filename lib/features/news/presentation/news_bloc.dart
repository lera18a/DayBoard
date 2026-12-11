import 'dart:async';

import 'package:day_board/core/config/app_config.dart';
import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/interest.dart';
import 'package:day_board/core/utils/clock.dart';
import 'package:day_board/features/news/domain/news_article.dart';
import 'package:day_board/features/news/domain/news_mark.dart';
import 'package:day_board/features/news/domain/news_marks_repository.dart';
import 'package:day_board/features/news/domain/news_ranking.dart';
import 'package:day_board/features/news/domain/news_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class NewsEvent {
  const NewsEvent();
}

final class NewsConfigured extends NewsEvent {
  const NewsConfigured({required this.locale, required this.interests});

  final String locale;
  final Set<Interest> interests;
}

final class NewsStarted extends NewsEvent {
  const NewsStarted();
}

final class NewsRefreshRequested extends NewsEvent {
  const NewsRefreshRequested();
}

final class NewsLocaleChanged extends NewsEvent {
  const NewsLocaleChanged(this.locale);

  final String locale;
}

final class NewsInterestsChanged extends NewsEvent {
  const NewsInterestsChanged(this.interests);

  final Set<Interest> interests;
}

final class NewsMarkChanged extends NewsEvent {
  const NewsMarkChanged({required this.articleId, required this.signal});

  final String articleId;
  final NewsSignal signal;
}

final class NewsResetAdaptationRequested extends NewsEvent {
  const NewsResetAdaptationRequested();
}

sealed class NewsState {
  const NewsState();
}

final class NewsLoading extends NewsState {
  const NewsLoading();
}

final class NewsFailure extends NewsState {
  const NewsFailure(this.failure);

  final AppFailure failure;
}

final class NewsReady extends NewsState {
  const NewsReady({
    required this.articles,
    required this.ranking,
    required this.marks,
    required this.fetchedAt,
    required this.isRefreshing,
    required this.partial,
    this.sourceFailure,
    this.marksFailure,
  });

  final List<NewsArticle> articles;
  final NewsRanking ranking;
  final List<NewsMark> marks;
  final DateTime fetchedAt;
  final bool isRefreshing;
  final bool partial;
  final AppFailure? sourceFailure;
  final AppFailure? marksFailure;

  NewsMark? markFor(String articleId) {
    for (final mark in marks) {
      if (mark.articleId == articleId) {
        return mark;
      }
    }
    return null;
  }

  NewsReady copyWith({
    List<NewsArticle>? articles,
    NewsRanking? ranking,
    List<NewsMark>? marks,
    DateTime? fetchedAt,
    bool? isRefreshing,
    bool? partial,
    AppFailure? sourceFailure,
    AppFailure? marksFailure,
    bool clearSourceFailure = false,
    bool clearMarksFailure = false,
  }) {
    return NewsReady(
      articles: articles ?? this.articles,
      ranking: ranking ?? this.ranking,
      marks: marks ?? this.marks,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      partial: partial ?? this.partial,
      sourceFailure: clearSourceFailure
          ? null
          : (sourceFailure ?? this.sourceFailure),
      marksFailure: clearMarksFailure
          ? null
          : (marksFailure ?? this.marksFailure),
    );
  }
}

final class NewsBloc extends Bloc<NewsEvent, NewsState> {
  NewsBloc({
    required this.repository,
    required this.marksRepository,
    required this.config,
    required this.clock,
    required String initialLocale,
    this.cacheTtl = const Duration(minutes: 15),
  }) : _locale = initialLocale,
       super(const NewsLoading()) {
    on<NewsConfigured>(_onConfigured);
    on<NewsStarted>(_onStarted);
    on<NewsRefreshRequested>(_onRefreshRequested);
    on<NewsLocaleChanged>(_onLocaleChanged);
    on<NewsInterestsChanged>(_onInterestsChanged);
    on<NewsMarkChanged>(_onMarkChanged);
    on<NewsResetAdaptationRequested>(_onResetAdaptation);
  }

  final NewsRepository repository;
  final NewsMarksRepository marksRepository;
  final AppConfig config;
  final Clock clock;
  final Duration cacheTtl;

  String _locale;
  Set<Interest> _interests = const <Interest>{};
  List<NewsMark> _marks = const <NewsMark>[];
  Map<String, int>? _movementBaseline;

  String get locale => _locale;

  Set<Interest> get interests => _interests;

  Set<String> get categories => _interests
      .map((interest) => interest.currentsCategory)
      .toSet();

  void _onConfigured(NewsConfigured event, Emitter<NewsState> emit) {
    _locale = event.locale;
    _interests = Set<Interest>.unmodifiable(event.interests);
  }

  Future<void> _onStarted(
    NewsStarted event,
    Emitter<NewsState> emit,
  ) async {
    await _load(emit);
  }

  Future<void> _onRefreshRequested(
    NewsRefreshRequested event,
    Emitter<NewsState> emit,
  ) async {
    _movementBaseline = null;
    await _refresh(emit);
  }

  Future<void> _onLocaleChanged(
    NewsLocaleChanged event,
    Emitter<NewsState> emit,
  ) async {
    if (event.locale == _locale) {
      return;
    }
    _locale = event.locale;
    _movementBaseline = null;
    emit(const NewsLoading());
    await _load(emit);
  }

  Future<void> _onInterestsChanged(
    NewsInterestsChanged event,
    Emitter<NewsState> emit,
  ) async {
    if (setEquals(event.interests, _interests)) {
      return;
    }
    _interests = Set<Interest>.unmodifiable(event.interests);

    final current = state;
    if (current is NewsReady && current.articles.isNotEmpty) {
      _movementBaseline = _rankMap(current.ranking);
      final ranking = _rankArticles(
        current.articles,
        previousRanks: _movementBaseline,
      );
      emit(
        current.copyWith(
          ranking: ranking,
          isRefreshing: true,
          clearSourceFailure: true,
        ),
      );
    }
    await _refresh(emit);
  }

  Future<void> _onMarkChanged(
    NewsMarkChanged event,
    Emitter<NewsState> emit,
  ) async {
    final current = state;
    if (current is! NewsReady) {
      return;
    }
    final article = _findArticle(current.articles, event.articleId);
    if (article == null) {
      return;
    }

    final existing = current.markFor(event.articleId);
    final marks = <NewsMark>[...current.marks];
    marks.removeWhere((mark) => mark.articleId == event.articleId);
    if (existing == null || existing.signal != event.signal) {
      marks.add(
        NewsMark(
          articleId: event.articleId,
          signal: event.signal,
          categories: article.categories,
          createdAt: clock.now().toUtc(),
        ),
      );
    }

    _marks = List<NewsMark>.unmodifiable(marks);
    final ranking = _rankArticles(current.articles);
    emit(
      current.copyWith(
        marks: _marks,
        ranking: ranking,
        clearMarksFailure: true,
      ),
    );

    final result = await marksRepository.saveAll(_marks);
    result.fold(
      (failure) => emit(
        (state as NewsReady).copyWith(marksFailure: failure),
      ),
      (_) {},
    );
  }

  Future<void> _onResetAdaptation(
    NewsResetAdaptationRequested event,
    Emitter<NewsState> emit,
  ) async {
    final current = state;
    if (current is! NewsReady) {
      return;
    }
    _marks = const <NewsMark>[];
    _movementBaseline = null;
    final ranking = _rankArticles(current.articles);
    emit(
      current.copyWith(
        marks: _marks,
        ranking: ranking,
        clearMarksFailure: true,
      ),
    );

    final result = await marksRepository.clear();
    result.fold(
      (failure) => emit(
        (state as NewsReady).copyWith(marksFailure: failure),
      ),
      (_) {},
    );
  }

  Future<void> _load(Emitter<NewsState> emit) async {
    final marksResult = await marksRepository.readAll();
    _marks = marksResult.getOrElse((_) => const <NewsMark>[]);

    final cachedResult = await repository.readCache(_locale);
    final cached = cachedResult.getOrElse((_) => null);

    if (cached != null) {
      final shouldRefresh =
          cached.isStale(clock.now(), cacheTtl) || !config.hasCurrentsKey;
      emit(
        NewsReady(
          articles: cached.articles,
          ranking: _rankArticles(cached.articles),
          marks: _marks,
          fetchedAt: cached.fetchedAt,
          isRefreshing: shouldRefresh,
          partial: cached.partial,
        ),
      );
      if (shouldRefresh) {
        await _refresh(emit);
      }
      return;
    }

    emit(const NewsLoading());
    await _refresh(emit);
  }

  Future<void> _refresh(Emitter<NewsState> emit) async {
    final current = state;

    if (!config.hasCurrentsKey) {
      const failure = UnauthorizedFailure();
      if (current is NewsReady && current.articles.isNotEmpty) {
        emit(
          current.copyWith(
            isRefreshing: false,
            sourceFailure: failure,
          ),
        );
      } else {
        emit(const NewsFailure(failure));
      }
      return;
    }

    if (current is NewsReady) {
      emit(current.copyWith(isRefreshing: true, clearSourceFailure: true));
    } else {
      emit(const NewsLoading());
    }

    final result = await repository.fetchFeed(
      locale: _locale,
      categories: categories,
      now: clock.now(),
    );

    result.fold(
      (failure) {
        final latest = state;
        if (latest is NewsReady && latest.articles.isNotEmpty) {
          emit(
            latest.copyWith(
              isRefreshing: false,
              sourceFailure: failure,
            ),
          );
        } else {
          emit(NewsFailure(failure));
        }
      },
      (feed) {
        unawaited(repository.writeCache(feed));
        final ranking = _rankArticles(
          feed.articles,
          previousRanks: _movementBaseline,
        );
        emit(
          NewsReady(
            articles: feed.articles,
            ranking: ranking,
            marks: _marks,
            fetchedAt: feed.fetchedAt,
            isRefreshing: false,
            partial: feed.partial,
          ),
        );
      },
    );
  }

  NewsRanking _rankArticles(
    List<NewsArticle> articles, {
    Map<String, int>? previousRanks,
  }) {
    return NewsRanker.rank(
      articles: articles,
      interests: _interests,
      marks: _marks,
      now: clock.now(),
      previousRanks: previousRanks,
    );
  }

  Map<String, int> _rankMap(NewsRanking ranking) {
    return <String, int>{
      for (var index = 0; index < ranking.articles.length; index++)
        ranking.articles[index].article.id: index + 1,
    };
  }

  NewsArticle? _findArticle(List<NewsArticle> articles, String id) {
    for (final article in articles) {
      if (article.id == id) {
        return article;
      }
    }
    return null;
  }
}
