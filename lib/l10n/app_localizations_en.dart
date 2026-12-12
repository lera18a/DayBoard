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
  String get themeSwitchToDark => 'Switch to dark theme';

  @override
  String get themeSwitchToLight => 'Switch to light theme';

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
  String get actionStart => 'Start';

  @override
  String get actionDone => 'Done';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileEdit => 'Edit';

  @override
  String get profileEditTitle => 'Edit profile';

  @override
  String profileGreeting(String name) {
    return 'Hi, $name!';
  }

  @override
  String get profileGreetingAnonymous => 'Hi!';

  @override
  String get profileNameLabel => 'Name';

  @override
  String get profileNameHint => 'How should we address you?';

  @override
  String get profileNameOptional => 'Optional';

  @override
  String get profileNameTooLong => 'Name must be 60 characters or fewer.';

  @override
  String get profileBirthDateLabel => 'Date of birth';

  @override
  String get profileBirthDateHint => 'Choose a date';

  @override
  String get profileBirthDateRequired => 'Enter your date of birth.';

  @override
  String get profileBirthDateFuture =>
      'The date of birth cannot be in the future.';

  @override
  String get profileBirthDateTooOld => 'The date must be after 1 January 1900.';

  @override
  String profileAgeYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
      zero: '0 years',
    );
    return '$_temp0';
  }

  @override
  String get profileInterestsTitle => 'Interests';

  @override
  String get profileInterestsHint =>
      'Choose any topics you like — this shapes the news feed.';

  @override
  String get profileNoInterests =>
      'No interests selected yet. News is ranked by your marks and freshness.';

  @override
  String get profileReset => 'Reset profile';

  @override
  String get profileResetTitle => 'Reset profile?';

  @override
  String get profileResetBody =>
      'Name, birth date and interests will be cleared. Events, habits and news marks will stay.';

  @override
  String get profileResetConfirm => 'Reset';

  @override
  String get profileOnboardingTitle => 'Tell us about yourself';

  @override
  String get profileOnboardingSubtitle =>
      'Your birth date sets your age, zodiac sign and daily horoscope.';

  @override
  String get zodiacAries => 'Aries';

  @override
  String get zodiacTaurus => 'Taurus';

  @override
  String get zodiacGemini => 'Gemini';

  @override
  String get zodiacCancer => 'Cancer';

  @override
  String get zodiacLeo => 'Leo';

  @override
  String get zodiacVirgo => 'Virgo';

  @override
  String get zodiacLibra => 'Libra';

  @override
  String get zodiacScorpio => 'Scorpio';

  @override
  String get zodiacSagittarius => 'Sagittarius';

  @override
  String get zodiacCapricorn => 'Capricorn';

  @override
  String get zodiacAquarius => 'Aquarius';

  @override
  String get zodiacPisces => 'Pisces';

  @override
  String get interestTechnology => 'Technology';

  @override
  String get interestBusiness => 'Business';

  @override
  String get interestScience => 'Science';

  @override
  String get interestHealth => 'Health';

  @override
  String get interestSports => 'Sports';

  @override
  String get interestEntertainment => 'Entertainment';

  @override
  String get interestPolitics => 'Politics';

  @override
  String get interestWorld => 'World';

  @override
  String get interestFinance => 'Finance';

  @override
  String get interestLifestyle => 'Lifestyle';

  @override
  String get interestFood => 'Food';

  @override
  String get interestGaming => 'Gaming';

  @override
  String get calendarTitle => 'Calendar';

  @override
  String get calendarEventsTitle => 'Events of the day';

  @override
  String get calendarToday => 'Today';

  @override
  String get calendarPreviousMonth => 'Previous month';

  @override
  String get calendarNextMonth => 'Next month';

  @override
  String get calendarNoEvents => 'No events for this day';

  @override
  String get calendarAddEvent => 'Add event';

  @override
  String get timelineTitle => 'Day timeline';

  @override
  String timelineEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events',
      one: '$count event',
      zero: 'No events',
    );
    return '$_temp0';
  }

  @override
  String timelineHabitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count habits',
      one: '$count habit',
      zero: 'No habits',
    );
    return '$_temp0';
  }

  @override
  String get timelineEmptyTitle => 'Nothing planned';

  @override
  String get timelineEmptyBody => 'No events for this day. Add the first one.';

  @override
  String get calendarNewEvent => 'New event';

  @override
  String get calendarEditEvent => 'Edit event';

  @override
  String get calendarEventTitle => 'Title';

  @override
  String get calendarEventDate => 'Date';

  @override
  String get calendarEventTitleRequired => 'Enter an event title.';

  @override
  String get calendarEventTitleTooLong =>
      'Title must be 120 characters or fewer.';

  @override
  String get calendarDescription => 'Description';

  @override
  String get calendarDescriptionHint => 'Optional details';

  @override
  String get calendarDescriptionTooLong =>
      'Description must be 500 characters or fewer.';

  @override
  String get calendarAllDay => 'All day';

  @override
  String get calendarStartTime => 'Start';

  @override
  String get calendarEndTime => 'End';

  @override
  String get calendarNoEndTime => 'No end time';

  @override
  String get calendarEndBeforeStart =>
      'End time must be later than start time.';

  @override
  String get calendarEndWithoutStart => 'Choose a start time first.';

  @override
  String get calendarColor => 'Colour';

  @override
  String get calendarDeleteEvent => 'Delete event';

  @override
  String get calendarDeleteEventConfirm =>
      'Delete this event? This cannot be undone.';

  @override
  String get eventColorPurple => 'Purple';

  @override
  String get eventColorPink => 'Pink';

  @override
  String get eventColorBlue => 'Blue';

  @override
  String get eventColorGreen => 'Green';

  @override
  String get eventColorOrange => 'Orange';

  @override
  String get habitsTitle => 'Habits';

  @override
  String get habitsAdd => 'Add habit';

  @override
  String get habitsAddShort => 'Add';

  @override
  String get habitsNew => 'New habit';

  @override
  String get habitsEdit => 'Edit habit';

  @override
  String get habitsName => 'Name';

  @override
  String get habitsNameRequired => 'Enter a habit name.';

  @override
  String get habitsNameTooLong => 'Name must be 60 characters or fewer.';

  @override
  String get habitsDuplicate => 'A habit with this name already exists.';

  @override
  String get habitsEmpty => 'No habits yet. Add your first one.';

  @override
  String get habitsFutureHint => 'You can mark only today and past days.';

  @override
  String get habitsStreakLabel => 'Streak';

  @override
  String habitsStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
      zero: '0 days',
    );
    return '$_temp0';
  }

  @override
  String get habitsHistoryTitle => 'Last 30 days';

  @override
  String get habitsMenuHistory => 'History';

  @override
  String get habitsMenuRename => 'Rename';

  @override
  String get habitsDelete => 'Delete habit';

  @override
  String get habitsDeleteBody => 'Delete this habit and its entire history?';

  @override
  String get habitsCompleted => 'Completed';

  @override
  String get habitsNotCompleted => 'Not completed';

  @override
  String get newsTitle => 'News';

  @override
  String get newsRefresh => 'Refresh news';

  @override
  String get newsOpen => 'Open article';

  @override
  String get newsEmpty => 'No news found. Try refreshing.';

  @override
  String newsUpdated(String time) {
    return 'Updated $time';
  }

  @override
  String newsCached(String time) {
    return 'Saved news from $time';
  }

  @override
  String get newsPartial => 'Some sources are temporarily unavailable.';

  @override
  String get newsScrollDown => 'Scroll down';

  @override
  String get newsSetupTitle => 'News API key is not configured';

  @override
  String get newsSetupBody =>
      'Add CURRENTS_API_KEY with --dart-define and run the app again. Step-by-step instructions are in README.md.';

  @override
  String get newsSetupCommand =>
      'flutter run -d chrome --dart-define=CURRENTS_API_KEY=your_key';

  @override
  String get newsSetupReadme => 'Open README';

  @override
  String get newsSetupBuildNote =>
      'Keys are read at build time. If you open an existing build/web, rebuild it with --dart-define.';

  @override
  String get horoscopeCorsHint =>
      'If the horoscope does not load, make sure the Java backend is running on port 8082.';

  @override
  String get horoscopeSetupBody =>
      'Start the Java backend and LibreTranslate. See README.md.';

  @override
  String get timeJustNow => 'just now';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get newsWhyThisFeed => 'Why this feed';

  @override
  String get newsInfluenceInterests => 'Interests';

  @override
  String get newsInfluenceLearned => 'Your marks';

  @override
  String get newsInfluenceRecency => 'Freshness: last 7 days';

  @override
  String get newsInfluenceDiversity =>
      'Diversity: no more than 4 stories per topic in the top 10';

  @override
  String newsInfluenceMarks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count marks',
      one: '1 mark',
      zero: 'No marks yet',
    );
    return '$_temp0';
  }

  @override
  String get newsInfluenceNoMarks =>
      'Like or dislike stories to tune the feed.';

  @override
  String get newsResetAdaptation => 'Reset adaptation';

  @override
  String get newsResetAdaptationBody =>
      'Your likes and dislikes will be cleared. Interests, cached news and other data stay.';

  @override
  String get newsResetAdaptationConfirm => 'Reset';

  @override
  String newsReasonInterest(String interest) {
    return 'Matches your interest: $interest';
  }

  @override
  String newsReasonLikedCategory(int count, String category) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You liked $count stories about $category',
      one: 'You liked 1 story about $category',
    );
    return '$_temp0';
  }

  @override
  String newsReasonDislikedCategory(int count, String category) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You marked $count $category stories as not interesting',
      one: 'You marked 1 $category story as not interesting',
    );
    return '$_temp0';
  }

  @override
  String get newsReasonMarkedLike => 'You marked this story as interesting';

  @override
  String get newsReasonMarkedDislike =>
      'You marked this story as not interesting';

  @override
  String get newsReasonFresh => 'Fresh story';

  @override
  String newsReasonPublished(String time) {
    return 'Published $time';
  }

  @override
  String get newsLike => 'Interesting';

  @override
  String get newsDislike => 'Not interesting';

  @override
  String newsRankUp(int count) {
    return 'Up $count';
  }

  @override
  String newsRankDown(int count) {
    return 'Down $count';
  }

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

  @override
  String get tarotMajor0Name => 'The Fool';

  @override
  String get tarotMajor0Meaning =>
      'A fresh start, curiosity and trusting the unknown.';

  @override
  String get tarotMajor1Name => 'The Magician';

  @override
  String get tarotMajor1Meaning =>
      'Willpower, skill and turning ideas into action.';

  @override
  String get tarotMajor2Name => 'The High Priestess';

  @override
  String get tarotMajor2Meaning =>
      'Intuition, inner knowledge and quiet observation.';

  @override
  String get tarotMajor3Name => 'The Empress';

  @override
  String get tarotMajor3Meaning => 'Care, abundance and creative growth.';

  @override
  String get tarotMajor4Name => 'The Emperor';

  @override
  String get tarotMajor4Meaning => 'Structure, authority and steady control.';

  @override
  String get tarotMajor5Name => 'The Hierophant';

  @override
  String get tarotMajor5Meaning => 'Tradition, learning and shared values.';

  @override
  String get tarotMajor6Name => 'The Lovers';

  @override
  String get tarotMajor6Meaning => 'Connection, choice and honest attraction.';

  @override
  String get tarotMajor7Name => 'The Chariot';

  @override
  String get tarotMajor7Meaning =>
      'Determination, momentum and moving forward.';

  @override
  String get tarotMajor8Name => 'Strength';

  @override
  String get tarotMajor8Meaning =>
      'Courage, patience and gentle inner strength.';

  @override
  String get tarotMajor9Name => 'The Hermit';

  @override
  String get tarotMajor9Meaning =>
      'Solitude, reflection and seeking your own truth.';

  @override
  String get tarotMajor10Name => 'Wheel of Fortune';

  @override
  String get tarotMajor10Meaning => 'Change, cycles and a turning point.';

  @override
  String get tarotMajor11Name => 'Justice';

  @override
  String get tarotMajor11Meaning =>
      'Balance, fairness and clear responsibility.';

  @override
  String get tarotMajor12Name => 'The Hanged Man';

  @override
  String get tarotMajor12Meaning =>
      'A pause, a new perspective and letting go.';

  @override
  String get tarotMajor13Name => 'Death';

  @override
  String get tarotMajor13Meaning =>
      'Ending, transformation and making room for renewal.';

  @override
  String get tarotMajor14Name => 'Temperance';

  @override
  String get tarotMajor14Meaning =>
      'Moderation, patience and blending opposites.';

  @override
  String get tarotMajor15Name => 'The Devil';

  @override
  String get tarotMajor15Meaning =>
      'Attachment, temptation and facing a limit.';

  @override
  String get tarotMajor16Name => 'The Tower';

  @override
  String get tarotMajor16Meaning => 'Sudden change, disruption and rebuilding.';

  @override
  String get tarotMajor17Name => 'The Star';

  @override
  String get tarotMajor17Meaning => 'Hope, healing and quiet inspiration.';

  @override
  String get tarotMajor18Name => 'The Moon';

  @override
  String get tarotMajor18Meaning =>
      'Uncertainty, dreams and listening to intuition.';

  @override
  String get tarotMajor19Name => 'The Sun';

  @override
  String get tarotMajor19Meaning => 'Joy, clarity and visible success.';

  @override
  String get tarotMajor20Name => 'Judgement';

  @override
  String get tarotMajor20Meaning => 'Awakening, reckoning and a new calling.';

  @override
  String get tarotMajor21Name => 'The World';

  @override
  String get tarotMajor21Meaning =>
      'Completion, wholeness and a wider perspective.';

  @override
  String get tarotRankAceName => 'Ace';

  @override
  String get tarotRankAceMeaning => 'a new beginning';

  @override
  String get tarotRankTwoName => 'Two';

  @override
  String get tarotRankTwoMeaning => 'a choice or balance';

  @override
  String get tarotRankThreeName => 'Three';

  @override
  String get tarotRankThreeMeaning => 'growth and first results';

  @override
  String get tarotRankFourName => 'Four';

  @override
  String get tarotRankFourMeaning => 'stability and a pause';

  @override
  String get tarotRankFiveName => 'Five';

  @override
  String get tarotRankFiveMeaning => 'conflict and change';

  @override
  String get tarotRankSixName => 'Six';

  @override
  String get tarotRankSixMeaning => 'harmony and movement';

  @override
  String get tarotRankSevenName => 'Seven';

  @override
  String get tarotRankSevenMeaning => 'a test and assessment';

  @override
  String get tarotRankEightName => 'Eight';

  @override
  String get tarotRankEightMeaning => 'movement and speed';

  @override
  String get tarotRankNineName => 'Nine';

  @override
  String get tarotRankNineMeaning => 'near completion';

  @override
  String get tarotRankTenName => 'Ten';

  @override
  String get tarotRankTenMeaning => 'the end of a cycle';

  @override
  String get tarotRankPageName => 'Page';

  @override
  String get tarotRankPageMeaning => 'curiosity and a first step';

  @override
  String get tarotRankKnightName => 'Knight';

  @override
  String get tarotRankKnightMeaning => 'action and pursuit';

  @override
  String get tarotRankQueenName => 'Queen';

  @override
  String get tarotRankQueenMeaning => 'care and maturity';

  @override
  String get tarotRankKingName => 'King';

  @override
  String get tarotRankKingMeaning => 'mastery and control';

  @override
  String get tarotSuitWandsName => 'Wands';

  @override
  String get tarotSuitWandsTheme => 'energy, will and action';

  @override
  String get tarotSuitCupsName => 'Cups';

  @override
  String get tarotSuitCupsTheme => 'feelings, relationships and inspiration';

  @override
  String get tarotSuitSwordsName => 'Swords';

  @override
  String get tarotSuitSwordsTheme => 'thoughts, decisions and conflict';

  @override
  String get tarotSuitPentaclesName => 'Pentacles';

  @override
  String get tarotSuitPentaclesTheme => 'money, work and the material world';

  @override
  String get affirmation0 => 'Today is enough. Start with one small step.';

  @override
  String get affirmation1 => 'You can move slowly and still arrive.';

  @override
  String get affirmation2 =>
      'Choose what gives you energy, not what drains it.';

  @override
  String get affirmation3 => 'A calm mind makes better decisions.';

  @override
  String get affirmation4 => 'One honest conversation can change the day.';

  @override
  String get affirmation5 => 'Rest is part of progress.';

  @override
  String get affirmation6 => 'Say no to what distracts you from what matters.';

  @override
  String get affirmation7 => 'You do not have to carry everything at once.';

  @override
  String get affirmation8 => 'Notice one good thing and let it grow.';

  @override
  String get affirmation9 => 'Your pace is the right pace for you.';

  @override
  String get affirmation10 => 'Ask for help before you are exhausted.';

  @override
  String get affirmation11 => 'Finish one thing before starting three.';

  @override
  String get entertainmentTitle => 'Entertainment';

  @override
  String get entertainmentToday => 'Today';

  @override
  String get entertainmentDisclaimer =>
      'Entertainment only. Not a prediction, advice or real news.';

  @override
  String get entertainmentRules => 'Rules';

  @override
  String get entertainmentRulesBody =>
      'One horoscope, affirmation, tarot card and dice value per day. Results cannot be repeated and history is not stored. New results appear tomorrow.';

  @override
  String get entertainmentSaveFailed => 'Could not save the result.';

  @override
  String get horoscopeTitle => 'Horoscope';

  @override
  String get horoscopeDemo => 'Demo';

  @override
  String get horoscopeDemoDateNote =>
      'Demo data does not follow the selected date.';

  @override
  String get horoscopeThemeLabel => 'Theme';

  @override
  String horoscopeEnergy(int rating) {
    return '$rating/5 energy';
  }

  @override
  String horoscopeLuckyColor(String value) {
    return 'Lucky colour: $value';
  }

  @override
  String horoscopeLuckyNumber(int value) {
    return 'Lucky number: $value';
  }

  @override
  String horoscopeCompatible(String value) {
    return 'Compatible sign: $value';
  }

  @override
  String horoscopeMoon(String value) {
    return 'Moon: $value';
  }

  @override
  String get horoscopeTranslationFallback =>
      'Translation unavailable — showing the English text.';

  @override
  String get horoscopeAttribution => 'Powered by FreeHoroscopeAPI';

  @override
  String get affirmationTitle => 'Daily affirmation';

  @override
  String get tarotTitle => 'Tarot';

  @override
  String get tarotChooseCard => 'Choose one card';

  @override
  String get tarotCardOfDay => 'Card of the day';

  @override
  String get tarotAlreadyDrawn =>
      'Today\'s card is already drawn. A new card appears tomorrow.';

  @override
  String get tarotRevealTitle => 'Your card';

  @override
  String get tarotOpenDetails => 'Open the full card';

  @override
  String get tarotUpright => 'Upright';

  @override
  String tarotFaceDownCard(int index) {
    return 'Face-down card $index';
  }

  @override
  String get diceTitle => 'Dice';

  @override
  String get diceRoll => 'Roll the dice';

  @override
  String get diceRolling => 'Rolling…';

  @override
  String diceDayNumber(int value) {
    return 'Day\'s number: $value';
  }

  @override
  String get diceAlreadyRolled =>
      'Today\'s number is already rolled. A new number appears tomorrow.';

  @override
  String tarotMinorName(String rank, String suit) {
    return '$rank of $suit';
  }

  @override
  String tarotMinorMeaning(String rankMeaning, String suitTheme) {
    return 'A theme of $rankMeaning in $suitTheme.';
  }
}
