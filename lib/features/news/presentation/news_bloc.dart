import 'dart:async';

import 'package:day_board/core/config/app_config.dart';
import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/utils/clock.dart';
import 'package:day_board/features/news/domain/news_article.dart';
import 'package:day_board/features/news/domain/news_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class NewsEvent {
  const NewsEvent();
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
  const NewsInterestsChanged(this.categories);

  final Set<String> categories;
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
    required this.fetchedAt,
    required this.isRefreshing,
    required this.partial,
    this.sourceFailure,
  });

  final List<NewsArticle> articles;
  final DateTime fetchedAt;
  final bool isRefreshing;
  final bool partial;
  final AppFailure? sourceFailure;

  NewsReady copyWith({
    List<NewsArticle>? articles,
    DateTime? fetchedAt,
    bool? isRefreshing,
    bool? partial,
    AppFailure? sourceFailure,
    bool clearSourceFailure = false,
  }) {
    return NewsReady(
      articles: articles ?? this.articles,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      partial: partial ?? this.partial,
      sourceFailure: clearSourceFailure
          ? null
          : (sourceFailure ?? this.sourceFailure),
    );
  }
}

final class NewsBloc extends Bloc<NewsEvent, NewsState> {
  NewsBloc({
    required this.repository,
    required this.config,
    required this.clock,
    required String initialLocale,
    this.cacheTtl = const Duration(minutes: 15),
  }) : _locale = initialLocale,
       super(const NewsLoading()) {
    on<NewsStarted>(_onStarted);
    on<NewsRefreshRequested>(_onRefreshRequested);
    on<NewsLocaleChanged>(_onLocaleChanged);
    on<NewsInterestsChanged>(_onInterestsChanged);
  }

  final NewsRepository repository;
  final AppConfig config;
  final Clock clock;
  final Duration cacheTtl;

  String _locale;
  Set<String> _categories = const <String>{};

  String get locale => _locale;

  Set<String> get categories => _categories;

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
    emit(const NewsLoading());
    await _load(emit);
  }

  Future<void> _onInterestsChanged(
    NewsInterestsChanged event,
    Emitter<NewsState> emit,
  ) async {
    if (setEquals(event.categories, _categories)) {
      return;
    }
    _categories = Set<String>.unmodifiable(event.categories);
    if (state is NewsReady || state is NewsFailure) {
      await _refresh(emit);
    }
  }

  Future<void> _load(Emitter<NewsState> emit) async {
    final cachedResult = await repository.readCache(_locale);
    final cached = cachedResult.getOrElse((_) => null);

    if (cached != null) {
      final shouldRefresh =
          cached.isStale(clock.now(), cacheTtl) || !config.hasCurrentsKey;
      emit(
        NewsReady(
          articles: cached.articles,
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
      categories: _categories,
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
        emit(
          NewsReady(
            articles: feed.articles,
            fetchedAt: feed.fetchedAt,
            isRefreshing: false,
            partial: feed.partial,
          ),
        );
      },
    );
  }
}
