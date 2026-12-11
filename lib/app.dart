import 'package:day_board/core/di/dependency_injector.dart';
import 'package:day_board/core/ui/theme/app_theme.dart';
import 'package:day_board/features/profile/presentation/profile_bloc.dart';
import 'package:day_board/features/profile/presentation/profile_gate.dart';
import 'package:day_board/l10n/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class DayBoardApp extends StatelessWidget {
  const DayBoardApp({
    super.key,
    required this.dependencies,
    this.locale,
  });

  final DependencyInjector dependencies;
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProfileBloc>(
      create: (_) => ProfileBloc(
        repository: dependencies.profileRepository,
        clock: dependencies.clock,
      )..add(const ProfileStarted()),
      child: MaterialApp(
        title: 'Day Board',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        locale: locale ?? const Locale('ru'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: const ProfileGate(),
      ),
    );
  }
}
