// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'Day Board';

  @override
  String get actionSave => 'Сохранить';

  @override
  String get actionCancel => 'Отмена';

  @override
  String get actionDelete => 'Удалить';

  @override
  String get actionRetry => 'Повторить';

  @override
  String get actionClose => 'Закрыть';

  @override
  String get actionRefresh => 'Обновить';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageEnglish => 'Английский';

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get failureNetwork =>
      'Нет соединения с сервером. Проверьте сеть и попробуйте снова.';

  @override
  String get failureTimeout =>
      'Запрос выполнялся слишком долго. Попробуйте снова.';

  @override
  String get failureUnauthorized => 'API-ключ отсутствует или неверен.';

  @override
  String failureQuota(int retryAfter) {
    String _temp0 = intl.Intl.pluralLogic(
      retryAfter,
      locale: localeName,
      other: '$retryAfter секунд',
      one: '1 секунду',
    );
    return 'Дневной лимит исчерпан. Повторите через $_temp0.';
  }

  @override
  String get failurePaymentRequired =>
      'На балансе сервиса недостаточно средств для этого запроса.';

  @override
  String failureServer(int statusCode) {
    return 'Ошибка сервера ($statusCode). Попробуйте позже.';
  }

  @override
  String get failureInvalidInput => 'В запросе есть некорректные данные.';

  @override
  String get failureStorage =>
      'Не удалось прочитать или сохранить локальные данные.';

  @override
  String get failureNotFound => 'Запрошенные данные не найдены.';

  @override
  String get failureUnavailable => 'Источник данных временно недоступен.';

  @override
  String get failureUnknown => 'Что-то пошло не так. Попробуйте снова.';
}
