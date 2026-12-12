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
  String get themeSwitchToDark => 'Включить тёмную тему';

  @override
  String get themeSwitchToLight => 'Включить светлую тему';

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
  String get profileInterestsHint =>
      'Выберите темы, которые вам интересны, — это влияет на новости.';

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
  String get timelineTitle => 'Лента дня';

  @override
  String timelineEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count события',
      many: '$count событий',
      few: '$count события',
      one: '$count событие',
      zero: 'Нет событий',
    );
    return '$_temp0';
  }

  @override
  String timelineHabitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count привычки',
      many: '$count привычек',
      few: '$count привычки',
      one: '$count привычка',
      zero: 'Нет привычек',
    );
    return '$_temp0';
  }

  @override
  String get timelineEmptyTitle => 'Пока пусто';

  @override
  String get timelineEmptyBody => 'На этот день нет событий. Добавьте первое.';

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
  String get habitsAddShort => 'Добавить';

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
  String get newsTitle => 'Новости';

  @override
  String get newsRefresh => 'Обновить новости';

  @override
  String get newsOpen => 'Открыть статью';

  @override
  String get newsEmpty => 'Новостей не найдено. Попробуйте обновить.';

  @override
  String newsUpdated(String time) {
    return 'Обновлено $time';
  }

  @override
  String newsCached(String time) {
    return 'Сохранённые новости от $time';
  }

  @override
  String get newsPartial => 'Часть источников временно недоступна.';

  @override
  String get newsScrollDown => 'Прокрутить вниз';

  @override
  String get newsSetupTitle => 'Ключ новостного API не настроен';

  @override
  String get newsSetupBody =>
      'Добавьте CURRENTS_API_KEY через --dart-define и запустите приложение заново. Пошаговая инструкция — в README.md.';

  @override
  String get newsSetupCommand =>
      'flutter run -d chrome --dart-define=CURRENTS_API_KEY=ваш_ключ';

  @override
  String get newsSetupReadme => 'Открыть README';

  @override
  String get newsSetupBuildNote =>
      'Ключи читаются при сборке. Если вы открываете готовый build/web, пересоберите его с --dart-define.';

  @override
  String get horoscopeCorsHint =>
      'Если гороскоп не загружается, проверьте, что Java-бэкенд запущен на порту 8082.';

  @override
  String get horoscopeSetupBody =>
      'Запустите Java-бэкенд и LibreTranslate. Подробнее — в README.md.';

  @override
  String get timeJustNow => 'только что';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минуты назад',
      many: '$count минут назад',
      few: '$count минуты назад',
      one: '1 минуту назад',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count часа назад',
      many: '$count часов назад',
      few: '$count часа назад',
      one: '1 час назад',
    );
    return '$_temp0';
  }

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня назад',
      many: '$count дней назад',
      few: '$count дня назад',
      one: '1 день назад',
    );
    return '$_temp0';
  }

  @override
  String get newsWhyThisFeed => 'Почему такая подборка';

  @override
  String get newsInfluenceInterests => 'Интересы';

  @override
  String get newsInfluenceLearned => 'Ваши отметки';

  @override
  String get newsInfluenceRecency => 'Свежесть: последние 7 дней';

  @override
  String get newsInfluenceDiversity =>
      'Разнообразие: не более 4 новостей одной темы в топ-10';

  @override
  String newsInfluenceMarks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count отметки',
      many: '$count отметок',
      few: '$count отметки',
      one: '1 отметка',
      zero: 'Отметок пока нет',
    );
    return '$_temp0';
  }

  @override
  String get newsInfluenceNoMarks =>
      'Ставьте «интересно» и «не интересно», чтобы настроить ленту.';

  @override
  String get newsResetAdaptation => 'Сбросить адаптацию';

  @override
  String get newsResetAdaptationBody =>
      'Лайки и дизлайки будут удалены. Интересы, кэш новостей и остальные данные останутся.';

  @override
  String get newsResetAdaptationConfirm => 'Сбросить';

  @override
  String newsReasonInterest(String interest) {
    return 'Совпадает с интересом: $interest';
  }

  @override
  String newsReasonLikedCategory(int count, String category) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Вам понравились $count новости по теме «$category»',
      many: 'Вам понравились $count новостей по теме «$category»',
      few: 'Вам понравились $count новости по теме «$category»',
      one: 'Вам понравилась 1 новость по теме «$category»',
    );
    return '$_temp0';
  }

  @override
  String newsReasonDislikedCategory(int count, String category) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Вы отметили $count новости по теме «$category» как неинтересные',
      many: 'Вы отметили $count новостей по теме «$category» как неинтересные',
      few: 'Вы отметили $count новости по теме «$category» как неинтересные',
      one: 'Вы отметили 1 новость по теме «$category» как неинтересную',
    );
    return '$_temp0';
  }

  @override
  String get newsReasonMarkedLike => 'Вы отметили эту новость как интересную';

  @override
  String get newsReasonMarkedDislike =>
      'Вы отметили эту новость как неинтересную';

  @override
  String get newsReasonFresh => 'Свежая новость';

  @override
  String newsReasonPublished(String time) {
    return 'Опубликовано $time';
  }

  @override
  String get newsLike => 'Интересно';

  @override
  String get newsDislike => 'Не интересно';

  @override
  String newsRankUp(int count) {
    return 'Выше на $count';
  }

  @override
  String newsRankDown(int count) {
    return 'Ниже на $count';
  }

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

  @override
  String get tarotMajor0Name => 'Шут';

  @override
  String get tarotMajor0Meaning =>
      'Новое начало, любопытство и доверие неизвестному.';

  @override
  String get tarotMajor1Name => 'Маг';

  @override
  String get tarotMajor1Meaning =>
      'Воля, мастерство и превращение идей в действие.';

  @override
  String get tarotMajor2Name => 'Верховная жрица';

  @override
  String get tarotMajor2Meaning =>
      'Интуиция, внутреннее знание и тихое наблюдение.';

  @override
  String get tarotMajor3Name => 'Императрица';

  @override
  String get tarotMajor3Meaning => 'Забота, изобилие и творческий рост.';

  @override
  String get tarotMajor4Name => 'Император';

  @override
  String get tarotMajor4Meaning =>
      'Структура, авторитет и устойчивый контроль.';

  @override
  String get tarotMajor5Name => 'Иерофант';

  @override
  String get tarotMajor5Meaning => 'Традиции, обучение и общие ценности.';

  @override
  String get tarotMajor6Name => 'Влюблённые';

  @override
  String get tarotMajor6Meaning => 'Связь, выбор и честное притяжение.';

  @override
  String get tarotMajor7Name => 'Колесница';

  @override
  String get tarotMajor7Meaning => 'Решимость, движение и стремление вперёд.';

  @override
  String get tarotMajor8Name => 'Сила';

  @override
  String get tarotMajor8Meaning =>
      'Смелость, терпение и мягкая внутренняя сила.';

  @override
  String get tarotMajor9Name => 'Отшельник';

  @override
  String get tarotMajor9Meaning =>
      'Уединение, размышление и поиск своей правды.';

  @override
  String get tarotMajor10Name => 'Колесо Фортуны';

  @override
  String get tarotMajor10Meaning => 'Перемены, циклы и поворотный момент.';

  @override
  String get tarotMajor11Name => 'Справедливость';

  @override
  String get tarotMajor11Meaning =>
      'Баланс, справедливость и ясная ответственность.';

  @override
  String get tarotMajor12Name => 'Повешенный';

  @override
  String get tarotMajor12Meaning => 'Пауза, новый взгляд и умение отпускать.';

  @override
  String get tarotMajor13Name => 'Смерть';

  @override
  String get tarotMajor13Meaning =>
      'Завершение, трансформация и место для обновления.';

  @override
  String get tarotMajor14Name => 'Умеренность';

  @override
  String get tarotMajor14Meaning =>
      'Умеренность, терпение и соединение противоположностей.';

  @override
  String get tarotMajor15Name => 'Дьявол';

  @override
  String get tarotMajor15Meaning =>
      'Привязанность, соблазн и встреча с ограничением.';

  @override
  String get tarotMajor16Name => 'Башня';

  @override
  String get tarotMajor16Meaning =>
      'Внезапные перемены, разрушение и перестройка.';

  @override
  String get tarotMajor17Name => 'Звезда';

  @override
  String get tarotMajor17Meaning => 'Надежда, исцеление и тихое вдохновение.';

  @override
  String get tarotMajor18Name => 'Луна';

  @override
  String get tarotMajor18Meaning => 'Неопределённость, сны и доверие интуиции.';

  @override
  String get tarotMajor19Name => 'Солнце';

  @override
  String get tarotMajor19Meaning => 'Радость, ясность и видимый успех.';

  @override
  String get tarotMajor20Name => 'Суд';

  @override
  String get tarotMajor20Meaning => 'Пробуждение, переоценка и новый призыв.';

  @override
  String get tarotMajor21Name => 'Мир';

  @override
  String get tarotMajor21Meaning =>
      'Завершённость, целостность и широкий взгляд.';

  @override
  String get tarotRankAceName => 'Туз';

  @override
  String get tarotRankAceMeaning => 'новое начало';

  @override
  String get tarotRankTwoName => 'Двойка';

  @override
  String get tarotRankTwoMeaning => 'выбор и баланс';

  @override
  String get tarotRankThreeName => 'Тройка';

  @override
  String get tarotRankThreeMeaning => 'рост и первые результаты';

  @override
  String get tarotRankFourName => 'Четвёрка';

  @override
  String get tarotRankFourMeaning => 'стабильность и пауза';

  @override
  String get tarotRankFiveName => 'Пятёрка';

  @override
  String get tarotRankFiveMeaning => 'конфликт и перемены';

  @override
  String get tarotRankSixName => 'Шестёрка';

  @override
  String get tarotRankSixMeaning => 'гармония и движение';

  @override
  String get tarotRankSevenName => 'Семёрка';

  @override
  String get tarotRankSevenMeaning => 'испытание и оценка';

  @override
  String get tarotRankEightName => 'Восьмёрка';

  @override
  String get tarotRankEightMeaning => 'движение и скорость';

  @override
  String get tarotRankNineName => 'Девятка';

  @override
  String get tarotRankNineMeaning => 'близость к завершению';

  @override
  String get tarotRankTenName => 'Десятка';

  @override
  String get tarotRankTenMeaning => 'завершение цикла';

  @override
  String get tarotRankPageName => 'Паж';

  @override
  String get tarotRankPageMeaning => 'любопытство и первый шаг';

  @override
  String get tarotRankKnightName => 'Рыцарь';

  @override
  String get tarotRankKnightMeaning => 'действие и стремление';

  @override
  String get tarotRankQueenName => 'Королева';

  @override
  String get tarotRankQueenMeaning => 'забота и зрелость';

  @override
  String get tarotRankKingName => 'Король';

  @override
  String get tarotRankKingMeaning => 'мастерство и контроль';

  @override
  String get tarotSuitWandsName => 'Жезлов';

  @override
  String get tarotSuitWandsTheme => 'энергии, воли и действий';

  @override
  String get tarotSuitCupsName => 'Кубков';

  @override
  String get tarotSuitCupsTheme => 'чувств, отношений и вдохновения';

  @override
  String get tarotSuitSwordsName => 'Мечей';

  @override
  String get tarotSuitSwordsTheme => 'мыслей, решений и конфликтов';

  @override
  String get tarotSuitPentaclesName => 'Пентаклей';

  @override
  String get tarotSuitPentaclesTheme => 'денег, работы и материального мира';

  @override
  String get affirmation0 =>
      'Сегодняшнего дня достаточно. Начните с одного маленького шага.';

  @override
  String get affirmation1 => 'Можно двигаться медленно и всё равно прийти.';

  @override
  String get affirmation2 =>
      'Выбирайте то, что даёт энергию, а не то, что её забирает.';

  @override
  String get affirmation3 => 'Спокойный ум принимает лучшие решения.';

  @override
  String get affirmation4 => 'Один честный разговор может изменить день.';

  @override
  String get affirmation5 => 'Отдых — часть движения вперёд.';

  @override
  String get affirmation6 => 'Говорите «нет» тому, что уводит от главного.';

  @override
  String get affirmation7 => 'Не обязательно нести всё сразу.';

  @override
  String get affirmation8 => 'Замечайте одно хорошее и позволяйте ему расти.';

  @override
  String get affirmation9 => 'Ваш темп — правильный для вас.';

  @override
  String get affirmation10 => 'Просите помощь до того, как устанете.';

  @override
  String get affirmation11 => 'Завершите одно дело, прежде чем начинать три.';

  @override
  String get entertainmentTitle => 'Развлечения';

  @override
  String get entertainmentToday => 'Сегодня';

  @override
  String get entertainmentDisclaimer =>
      'Только для развлечения. Не прогноз, не совет и не реальные новости.';

  @override
  String get entertainmentRules => 'Правила';

  @override
  String get entertainmentRulesBody =>
      'Один гороскоп, установка, карта Таро и число кубика на день. Повторить результат нельзя, история не сохраняется. Новые результаты появятся завтра.';

  @override
  String get entertainmentSaveFailed => 'Не удалось сохранить результат.';

  @override
  String get horoscopeTitle => 'Гороскоп';

  @override
  String get horoscopeDemo => 'Демо';

  @override
  String get horoscopeDemoDateNote =>
      'Демо-данные не учитывают выбранную дату.';

  @override
  String get horoscopeThemeLabel => 'Тема';

  @override
  String horoscopeEnergy(int rating) {
    return 'Энергия $rating/5';
  }

  @override
  String horoscopeLuckyColor(String value) {
    return 'Счастливый цвет: $value';
  }

  @override
  String horoscopeLuckyNumber(int value) {
    return 'Счастливое число: $value';
  }

  @override
  String horoscopeCompatible(String value) {
    return 'Совместимый знак: $value';
  }

  @override
  String horoscopeMoon(String value) {
    return 'Луна: $value';
  }

  @override
  String get horoscopeTranslationFallback =>
      'Перевод недоступен — показан английский текст.';

  @override
  String get horoscopeAttribution => 'Powered by FreeHoroscopeAPI';

  @override
  String get affirmationTitle => 'Установка дня';

  @override
  String get tarotTitle => 'Таро';

  @override
  String get tarotChooseCard => 'Выберите одну карту';

  @override
  String get tarotCardOfDay => 'Карта дня';

  @override
  String get tarotAlreadyDrawn =>
      'Карта на сегодня уже выбрана. Новая появится завтра.';

  @override
  String get tarotRevealTitle => 'Ваша карта';

  @override
  String get tarotOpenDetails => 'Открыть карту полностью';

  @override
  String get tarotUpright => 'Прямое положение';

  @override
  String tarotFaceDownCard(int index) {
    return 'Карта рубашкой вверх $index';
  }

  @override
  String get diceTitle => 'Кубик';

  @override
  String get diceRoll => 'Бросить кубик';

  @override
  String get diceRolling => 'Кубик катится…';

  @override
  String diceDayNumber(int value) {
    return 'Число дня: $value';
  }

  @override
  String get diceAlreadyRolled =>
      'Число на сегодня уже выбрано. Новое появится завтра.';

  @override
  String tarotMinorName(String rank, String suit) {
    return '$rank $suit';
  }

  @override
  String tarotMinorMeaning(String rankMeaning, String suitTheme) {
    return 'Тема: $rankMeaning в сфере $suitTheme.';
  }
}
