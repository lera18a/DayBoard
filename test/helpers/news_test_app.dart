import 'package:day_board/core/config/app_config.dart';
import 'package:day_board/core/domain/interest.dart';
import 'package:day_board/core/ui/link_launcher.dart';
import 'package:day_board/core/ui/theme/app_theme.dart';
import 'package:day_board/core/utils/clock.dart';
import 'package:day_board/features/news/domain/news_marks_repository.dart';
import 'package:day_board/features/news/domain/news_repository.dart';
import 'package:day_board/features/news/presentation/news_bloc.dart';
import 'package:day_board/features/news/presentation/news_tile.dart';
import 'package:day_board/l10n/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_news_marks_repository.dart';

final class RecordingLinkLauncher implements LinkLauncher {
  final List<Uri> opened = <Uri>[];

  @override
  Future<bool> open(Uri uri) async {
    opened.add(uri);
    return true;
  }
}

Widget buildNewsTestApp({
  required NewsRepository repository,
  required Clock clock,
  NewsMarksRepository? marksRepository,
  AppConfig? config,
  Locale locale = const Locale('en'),
  LinkLauncher? linkLauncher,
  Set<Interest> interests = const <Interest>{},
}) {
  final effectiveConfig =
      config ??
      const AppConfig(currentsApiKey: 'key', vedikaApiKey: '');
  final launcher = linkLauncher ?? RecordingLinkLauncher();
  final marks = marksRepository ?? FakeNewsMarksRepository();

  return BlocProvider<NewsBloc>(
    create: (_) => NewsBloc(
      repository: repository,
      marksRepository: marks,
      config: effectiveConfig,
      clock: clock,
      initialLocale: locale.languageCode,
    )
      ..add(
        NewsConfigured(
          locale: locale.languageCode,
          interests: interests,
        ),
      )
      ..add(const NewsStarted()),
    child: MaterialApp(
      theme: buildAppTheme(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: Scaffold(
        appBar: AppBar(title: const Text('Day Board')),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: NewsTile(linkLauncher: launcher),
          ),
        ),
      ),
    ),
  );
}
