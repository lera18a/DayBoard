// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Day Board';

  @override
  String get actionSave => 'Save';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionRetry => 'Retry';

  @override
  String get actionClose => 'Close';

  @override
  String get actionRefresh => 'Refresh';

  @override
  String get languageRussian => 'Russian';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get failureNetwork =>
      'No connection to the server. Check your network and try again.';

  @override
  String get failureTimeout => 'The request took too long. Try again.';

  @override
  String get failureUnauthorized => 'The API key is missing or invalid.';

  @override
  String failureQuota(int retryAfter) {
    String _temp0 = intl.Intl.pluralLogic(
      retryAfter,
      locale: localeName,
      other: '$retryAfter seconds',
      one: '1 second',
    );
    return 'Daily limit reached. Try again in $_temp0.';
  }

  @override
  String get failurePaymentRequired =>
      'The service balance is insufficient for this request.';

  @override
  String failureServer(int statusCode) {
    return 'Server error ($statusCode). Try again later.';
  }

  @override
  String get failureInvalidInput => 'The request contains invalid data.';

  @override
  String get failureStorage => 'Could not read or save local data.';

  @override
  String get failureNotFound => 'The requested data was not found.';

  @override
  String get failureUnavailable =>
      'The data source is temporarily unavailable.';

  @override
  String get failureUnknown => 'Something went wrong. Try again.';
}
