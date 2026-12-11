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
  String get actionStart => 'Начать';

  @override
  String get actionDone => 'Готово';

  @override
  String get profileTitle => 'Профиль';

  @override
  String get profileEdit => 'Изменить';

  @override
  String get profileEditTitle => 'Редактировать профиль';

  @override
  String profileGreeting(String name) {
    return 'Привет, $name!';
  }

  @override
  String get profileGreetingAnonymous => 'Привет!';

  @override
  String get profileNameLabel => 'Имя';

  @override
  String get profileNameHint => 'Как к вам обращаться?';

  @override
  String get profileNameOptional => 'Необязательно';

  @override
  String get profileNameTooLong => 'Имя должно быть не длиннее 60 символов.';

  @override
  String get profileBirthDateLabel => 'Дата рождения';

  @override
  String get profileBirthDateHint => 'Выберите дату';

  @override
  String get profileBirthDateRequired => 'Укажите дату рождения.';

  @override
  String get profileBirthDateFuture => 'Дата рождения не может быть в будущем.';

  @override
  String get profileBirthDateTooOld =>
      'Дата должна быть позже 1 января 1900 года.';

  @override
  String profileAgeYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count года',
      many: '$count лет',
      few: '$count года',
      one: '1 год',
      zero: '0 лет',
    );
    return '$_temp0';
  }

  @override
  String get profileInterestsTitle => 'Интересы';

  @override
  String get profileInterestsHint => 'Выберите 2–3 для начала';

  @override
  String get profileNoInterests =>
      'Интересы не выбраны. Новости сортируются по вашим отметкам и свежести.';

  @override
  String get profileReset => 'Сбросить профиль';

  @override
  String get profileResetTitle => 'Сбросить профиль?';

  @override
  String get profileResetBody =>
      'Имя, дата рождения и интересы будут удалены. События, привычки и отметки новостей останутся.';

  @override
  String get profileResetConfirm => 'Сбросить';

  @override
  String get profileOnboardingTitle => 'Расскажите о себе';

  @override
  String get profileOnboardingSubtitle =>
      'Дата рождения определяет возраст, знак зодиака и ежедневный гороскоп.';

  @override
  String get zodiacAries => 'Овен';

  @override
  String get zodiacTaurus => 'Телец';

  @override
  String get zodiacGemini => 'Близнецы';

  @override
  String get zodiacCancer => 'Рак';

  @override
  String get zodiacLeo => 'Лев';

  @override
  String get zodiacVirgo => 'Дева';

  @override
  String get zodiacLibra => 'Весы';

  @override
  String get zodiacScorpio => 'Скорпион';

  @override
  String get zodiacSagittarius => 'Стрелец';

  @override
  String get zodiacCapricorn => 'Козерог';

  @override
  String get zodiacAquarius => 'Водолей';

  @override
  String get zodiacPisces => 'Рыбы';

  @override
  String get interestTechnology => 'Технологии';

  @override
  String get interestBusiness => 'Бизнес';

  @override
  String get interestScience => 'Наука';

  @override
  String get interestHealth => 'Здоровье';

  @override
  String get interestSports => 'Спорт';

  @override
  String get interestEntertainment => 'Развлечения';

  @override
  String get interestPolitics => 'Политика';

  @override
  String get interestWorld => 'Мир';

  @override
  String get interestFinance => 'Финансы';

  @override
  String get interestLifestyle => 'Лайфстайл';

  @override
  String get interestFood => 'Еда';

  @override
  String get interestGaming => 'Игры';

  @override
  String get calendarTitle => 'Календарь';

  @override
  String get calendarEventsTitle => 'События дня';

  @override
  String get calendarToday => 'Сегодня';

  @override
  String get calendarPreviousMonth => 'Предыдущий месяц';

  @override
  String get calendarNextMonth => 'Следующий месяц';

  @override
  String get calendarNoEvents => 'На этот день событий нет';

  @override
  String get calendarAddEvent => 'Добавить событие';

  @override
  String get calendarNewEvent => 'Новое событие';

  @override
  String get calendarEditEvent => 'Редактировать событие';

  @override
  String get calendarEventTitle => 'Название';

  @override
  String get calendarEventDate => 'Дата';

  @override
  String get calendarEventTitleRequired => 'Укажите название события.';

  @override
  String get calendarEventTitleTooLong => 'Название не длиннее 120 символов.';

  @override
  String get calendarDescription => 'Описание';

  @override
  String get calendarDescriptionHint => 'Необязательные детали';

  @override
  String get calendarDescriptionTooLong => 'Описание не длиннее 500 символов.';

  @override
  String get calendarAllDay => 'Весь день';

  @override
  String get calendarStartTime => 'Начало';

  @override
  String get calendarEndTime => 'Окончание';

  @override
  String get calendarNoEndTime => 'Без окончания';

  @override
  String get calendarEndBeforeStart => 'Окончание должно быть позже начала.';

  @override
  String get calendarEndWithoutStart => 'Сначала выберите начало.';

  @override
  String get calendarColor => 'Цвет';

  @override
  String get calendarDeleteEvent => 'Удалить событие';

  @override
  String get calendarDeleteEventConfirm =>
      'Удалить это событие? Действие нельзя отменить.';

  @override
  String get eventColorPurple => 'Фиолетовый';

  @override
  String get eventColorPink => 'Розовый';

  @override
  String get eventColorBlue => 'Синий';

  @override
  String get eventColorGreen => 'Зелёный';

  @override
  String get eventColorOrange => 'Оранжевый';

  @override
  String get habitsTitle => 'Привычки';

  @override
  String get habitsAdd => 'Добавить привычку';

  @override
  String get habitsNew => 'Новая привычка';

  @override
  String get habitsEdit => 'Редактировать привычку';

  @override
  String get habitsName => 'Название';

  @override
  String get habitsNameRequired => 'Укажите название привычки.';

  @override
  String get habitsNameTooLong => 'Название не длиннее 60 символов.';

  @override
  String get habitsDuplicate => 'Привычка с таким названием уже есть.';

  @override
  String get habitsEmpty => 'Привычек пока нет. Добавьте первую.';

  @override
  String get habitsFutureHint => 'Отмечать можно только сегодня и в прошлом.';

  @override
  String get habitsStreakLabel => 'Серия';

  @override
  String habitsStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '1 день',
      zero: '0 дней',
    );
    return '$_temp0';
  }

  @override
  String get habitsHistoryTitle => 'Последние 30 дней';

  @override
  String get habitsMenuHistory => 'История';

  @override
  String get habitsMenuRename => 'Переименовать';

  @override
  String get habitsDelete => 'Удалить привычку';

  @override
  String get habitsDeleteBody => 'Удалить привычку и всю её историю?';

  @override
  String get habitsCompleted => 'Выполнено';

  @override
  String get habitsNotCompleted => 'Не выполнено';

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
