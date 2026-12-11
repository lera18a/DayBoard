import 'dart:math';

import 'package:day_board/core/domain/zodiac_sign.dart';
import 'package:day_board/core/ui/theme/app_theme.dart';
import 'package:day_board/core/utils/clock.dart';
import 'package:day_board/features/entertainment/domain/entertainment_repository.dart';
import 'package:day_board/features/entertainment/domain/horoscope_source.dart';
import 'package:day_board/features/entertainment/presentation/entertainment_bloc.dart';
import 'package:day_board/features/entertainment/presentation/entertainment_tile.dart';
import 'package:day_board/l10n/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

Widget buildEntertainmentTestApp({
  required HoroscopeSource horoscopeSource,
  required HoroscopeCacheRepository horoscopeCache,
  required EntertainmentRepository repository,
  required Clock clock,
  Locale locale = const Locale('en'),
  ZodiacSign sign = ZodiacSign.sagittarius,
  Random? random,
}) {
  return BlocProvider<EntertainmentBloc>(
    create: (_) => EntertainmentBloc(
      horoscopeClient: horoscopeSource,
      horoscopeCache: horoscopeCache,
      repository: repository,
      clock: clock,
      initialLanguage: locale.languageCode,
      random: random,
    )
      ..add(const EntertainmentStarted())
      ..add(EntertainmentSignChanged(sign)),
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
            child: const EntertainmentTile(),
          ),
        ),
      ),
    ),
  );
}
