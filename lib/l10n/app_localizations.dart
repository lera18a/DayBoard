// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Day Board'**
  String get appName;

  /// No description provided for @themeSwitchToDark.
  ///
  /// In en, this message translates to:
  /// **'Switch to dark theme'**
  String get themeSwitchToDark;

  /// No description provided for @themeSwitchToLight.
  ///
  /// In en, this message translates to:
  /// **'Switch to light theme'**
  String get themeSwitchToLight;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get actionRetry;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @actionRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get actionRefresh;

  /// No description provided for @languageRussian.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get languageRussian;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @actionStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get actionStart;

  /// No description provided for @actionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get actionDone;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get profileEdit;

  /// No description provided for @profileEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileEditTitle;

  /// No description provided for @profileGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}!'**
  String profileGreeting(String name);

  /// No description provided for @profileGreetingAnonymous.
  ///
  /// In en, this message translates to:
  /// **'Hi!'**
  String get profileGreetingAnonymous;

  /// No description provided for @profileNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get profileNameLabel;

  /// No description provided for @profileNameHint.
  ///
  /// In en, this message translates to:
  /// **'How should we address you?'**
  String get profileNameHint;

  /// No description provided for @profileNameOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get profileNameOptional;

  /// No description provided for @profileNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Name must be 60 characters or fewer.'**
  String get profileNameTooLong;

  /// No description provided for @profileBirthDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get profileBirthDateLabel;

  /// No description provided for @profileBirthDateHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get profileBirthDateHint;

  /// No description provided for @profileBirthDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your date of birth.'**
  String get profileBirthDateRequired;

  /// No description provided for @profileBirthDateFuture.
  ///
  /// In en, this message translates to:
  /// **'The date of birth cannot be in the future.'**
  String get profileBirthDateFuture;

  /// No description provided for @profileBirthDateTooOld.
  ///
  /// In en, this message translates to:
  /// **'The date must be after 1 January 1900.'**
  String get profileBirthDateTooOld;

  /// No description provided for @profileAgeYears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 years} =1{1 year} other{{count} years}}'**
  String profileAgeYears(int count);

  /// No description provided for @profileInterestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get profileInterestsTitle;

  /// No description provided for @profileInterestsHint.
  ///
  /// In en, this message translates to:
  /// **'Choose any topics you like — this shapes the news feed.'**
  String get profileInterestsHint;

  /// No description provided for @profileNoInterests.
  ///
  /// In en, this message translates to:
  /// **'No interests selected yet. News is ranked by your marks and freshness.'**
  String get profileNoInterests;

  /// No description provided for @profileReset.
  ///
  /// In en, this message translates to:
  /// **'Reset profile'**
  String get profileReset;

  /// No description provided for @profileResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset profile?'**
  String get profileResetTitle;

  /// No description provided for @profileResetBody.
  ///
  /// In en, this message translates to:
  /// **'Name, birth date and interests will be cleared. Events, habits and news marks will stay.'**
  String get profileResetBody;

  /// No description provided for @profileResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get profileResetConfirm;

  /// No description provided for @profileOnboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us about yourself'**
  String get profileOnboardingTitle;

  /// No description provided for @profileOnboardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your birth date sets your age, zodiac sign and daily horoscope.'**
  String get profileOnboardingSubtitle;

  /// No description provided for @zodiacAries.
  ///
  /// In en, this message translates to:
  /// **'Aries'**
  String get zodiacAries;

  /// No description provided for @zodiacTaurus.
  ///
  /// In en, this message translates to:
  /// **'Taurus'**
  String get zodiacTaurus;

  /// No description provided for @zodiacGemini.
  ///
  /// In en, this message translates to:
  /// **'Gemini'**
  String get zodiacGemini;

  /// No description provided for @zodiacCancer.
  ///
  /// In en, this message translates to:
  /// **'Cancer'**
  String get zodiacCancer;

  /// No description provided for @zodiacLeo.
  ///
  /// In en, this message translates to:
  /// **'Leo'**
  String get zodiacLeo;

  /// No description provided for @zodiacVirgo.
  ///
  /// In en, this message translates to:
  /// **'Virgo'**
  String get zodiacVirgo;

  /// No description provided for @zodiacLibra.
  ///
  /// In en, this message translates to:
  /// **'Libra'**
  String get zodiacLibra;

  /// No description provided for @zodiacScorpio.
  ///
  /// In en, this message translates to:
  /// **'Scorpio'**
  String get zodiacScorpio;

  /// No description provided for @zodiacSagittarius.
  ///
  /// In en, this message translates to:
  /// **'Sagittarius'**
  String get zodiacSagittarius;

  /// No description provided for @zodiacCapricorn.
  ///
  /// In en, this message translates to:
  /// **'Capricorn'**
  String get zodiacCapricorn;

  /// No description provided for @zodiacAquarius.
  ///
  /// In en, this message translates to:
  /// **'Aquarius'**
  String get zodiacAquarius;

  /// No description provided for @zodiacPisces.
  ///
  /// In en, this message translates to:
  /// **'Pisces'**
  String get zodiacPisces;

  /// No description provided for @interestTechnology.
  ///
  /// In en, this message translates to:
  /// **'Technology'**
  String get interestTechnology;

  /// No description provided for @interestBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get interestBusiness;

  /// No description provided for @interestScience.
  ///
  /// In en, this message translates to:
  /// **'Science'**
  String get interestScience;

  /// No description provided for @interestHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get interestHealth;

  /// No description provided for @interestSports.
  ///
  /// In en, this message translates to:
  /// **'Sports'**
  String get interestSports;

  /// No description provided for @interestEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get interestEntertainment;

  /// No description provided for @interestPolitics.
  ///
  /// In en, this message translates to:
  /// **'Politics'**
  String get interestPolitics;

  /// No description provided for @interestWorld.
  ///
  /// In en, this message translates to:
  /// **'World'**
  String get interestWorld;

  /// No description provided for @interestFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get interestFinance;

  /// No description provided for @interestLifestyle.
  ///
  /// In en, this message translates to:
  /// **'Lifestyle'**
  String get interestLifestyle;

  /// No description provided for @interestFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get interestFood;

  /// No description provided for @interestGaming.
  ///
  /// In en, this message translates to:
  /// **'Gaming'**
  String get interestGaming;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendarTitle;

  /// No description provided for @calendarEventsTitle.
  ///
  /// In en, this message translates to:
  /// **'Events of the day'**
  String get calendarEventsTitle;

  /// No description provided for @calendarToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get calendarToday;

  /// No description provided for @calendarPreviousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get calendarPreviousMonth;

  /// No description provided for @calendarNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get calendarNextMonth;

  /// No description provided for @calendarNoEvents.
  ///
  /// In en, this message translates to:
  /// **'No events for this day'**
  String get calendarNoEvents;

  /// No description provided for @calendarAddEvent.
  ///
  /// In en, this message translates to:
  /// **'Add event'**
  String get calendarAddEvent;

  /// No description provided for @timelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Day timeline'**
  String get timelineTitle;

  /// No description provided for @timelineEventsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No events} one{{count} event} other{{count} events}}'**
  String timelineEventsCount(int count);

  /// No description provided for @timelineHabitsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No habits} one{{count} habit} other{{count} habits}}'**
  String timelineHabitsCount(int count);

  /// No description provided for @timelineEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned'**
  String get timelineEmptyTitle;

  /// No description provided for @timelineEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'No events for this day. Add the first one.'**
  String get timelineEmptyBody;

  /// No description provided for @calendarNewEvent.
  ///
  /// In en, this message translates to:
  /// **'New event'**
  String get calendarNewEvent;

  /// No description provided for @calendarEditEvent.
  ///
  /// In en, this message translates to:
  /// **'Edit event'**
  String get calendarEditEvent;

  /// No description provided for @calendarEventTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get calendarEventTitle;

  /// No description provided for @calendarEventDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get calendarEventDate;

  /// No description provided for @calendarEventTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an event title.'**
  String get calendarEventTitleRequired;

  /// No description provided for @calendarEventTitleTooLong.
  ///
  /// In en, this message translates to:
  /// **'Title must be 120 characters or fewer.'**
  String get calendarEventTitleTooLong;

  /// No description provided for @calendarDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get calendarDescription;

  /// No description provided for @calendarDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Optional details'**
  String get calendarDescriptionHint;

  /// No description provided for @calendarDescriptionTooLong.
  ///
  /// In en, this message translates to:
  /// **'Description must be 500 characters or fewer.'**
  String get calendarDescriptionTooLong;

  /// No description provided for @calendarAllDay.
  ///
  /// In en, this message translates to:
  /// **'All day'**
  String get calendarAllDay;

  /// No description provided for @calendarStartTime.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get calendarStartTime;

  /// No description provided for @calendarEndTime.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get calendarEndTime;

  /// No description provided for @calendarNoEndTime.
  ///
  /// In en, this message translates to:
  /// **'No end time'**
  String get calendarNoEndTime;

  /// No description provided for @calendarEndBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'End time must be later than start time.'**
  String get calendarEndBeforeStart;

  /// No description provided for @calendarEndWithoutStart.
  ///
  /// In en, this message translates to:
  /// **'Choose a start time first.'**
  String get calendarEndWithoutStart;

  /// No description provided for @calendarColor.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get calendarColor;

  /// No description provided for @calendarDeleteEvent.
  ///
  /// In en, this message translates to:
  /// **'Delete event'**
  String get calendarDeleteEvent;

  /// No description provided for @calendarDeleteEventConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this event? This cannot be undone.'**
  String get calendarDeleteEventConfirm;

  /// No description provided for @eventColorPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get eventColorPurple;

  /// No description provided for @eventColorPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get eventColorPink;

  /// No description provided for @eventColorBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get eventColorBlue;

  /// No description provided for @eventColorGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get eventColorGreen;

  /// No description provided for @eventColorOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get eventColorOrange;

  /// No description provided for @habitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get habitsTitle;

  /// No description provided for @habitsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add habit'**
  String get habitsAdd;

  /// No description provided for @habitsAddShort.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get habitsAddShort;

  /// No description provided for @habitsNew.
  ///
  /// In en, this message translates to:
  /// **'New habit'**
  String get habitsNew;

  /// No description provided for @habitsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit habit'**
  String get habitsEdit;

  /// No description provided for @habitsName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get habitsName;

  /// No description provided for @habitsNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a habit name.'**
  String get habitsNameRequired;

  /// No description provided for @habitsNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Name must be 60 characters or fewer.'**
  String get habitsNameTooLong;

  /// No description provided for @habitsDuplicate.
  ///
  /// In en, this message translates to:
  /// **'A habit with this name already exists.'**
  String get habitsDuplicate;

  /// No description provided for @habitsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No habits yet. Add your first one.'**
  String get habitsEmpty;

  /// No description provided for @habitsFutureHint.
  ///
  /// In en, this message translates to:
  /// **'You can mark only today and past days.'**
  String get habitsFutureHint;

  /// No description provided for @habitsStreakLabel.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get habitsStreakLabel;

  /// No description provided for @habitsStreakDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 days} =1{1 day} other{{count} days}}'**
  String habitsStreakDays(int count);

  /// No description provided for @habitsHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get habitsHistoryTitle;

  /// No description provided for @habitsMenuHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get habitsMenuHistory;

  /// No description provided for @habitsMenuRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get habitsMenuRename;

  /// No description provided for @habitsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete habit'**
  String get habitsDelete;

  /// No description provided for @habitsDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Delete this habit and its entire history?'**
  String get habitsDeleteBody;

  /// No description provided for @habitsCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get habitsCompleted;

  /// No description provided for @habitsNotCompleted.
  ///
  /// In en, this message translates to:
  /// **'Not completed'**
  String get habitsNotCompleted;

  /// No description provided for @newsTitle.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get newsTitle;

  /// No description provided for @newsRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh news'**
  String get newsRefresh;

  /// No description provided for @newsOpen.
  ///
  /// In en, this message translates to:
  /// **'Open article'**
  String get newsOpen;

  /// No description provided for @newsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No news found. Try refreshing.'**
  String get newsEmpty;

  /// No description provided for @newsUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated {time}'**
  String newsUpdated(String time);

  /// No description provided for @newsCached.
  ///
  /// In en, this message translates to:
  /// **'Saved news from {time}'**
  String newsCached(String time);

  /// No description provided for @newsPartial.
  ///
  /// In en, this message translates to:
  /// **'Some sources are temporarily unavailable.'**
  String get newsPartial;

  /// No description provided for @newsScrollDown.
  ///
  /// In en, this message translates to:
  /// **'Scroll down'**
  String get newsScrollDown;

  /// No description provided for @newsSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'News API key is not configured'**
  String get newsSetupTitle;

  /// No description provided for @newsSetupBody.
  ///
  /// In en, this message translates to:
  /// **'Add CURRENTS_API_KEY with --dart-define and run the app again. Step-by-step instructions are in README.md.'**
  String get newsSetupBody;

  /// No description provided for @newsSetupCommand.
  ///
  /// In en, this message translates to:
  /// **'flutter run -d chrome --dart-define=CURRENTS_API_KEY=your_key'**
  String get newsSetupCommand;

  /// No description provided for @newsSetupReadme.
  ///
  /// In en, this message translates to:
  /// **'Open README'**
  String get newsSetupReadme;

  /// No description provided for @newsSetupBuildNote.
  ///
  /// In en, this message translates to:
  /// **'Keys are read at build time. If you open an existing build/web, rebuild it with --dart-define.'**
  String get newsSetupBuildNote;

  /// No description provided for @horoscopeCorsHint.
  ///
  /// In en, this message translates to:
  /// **'If the horoscope does not load, make sure the Java backend is running on port 8082.'**
  String get horoscopeCorsHint;

  /// No description provided for @horoscopeSetupBody.
  ///
  /// In en, this message translates to:
  /// **'Start the Java backend and LibreTranslate. See README.md.'**
  String get horoscopeSetupBody;

  /// No description provided for @timeJustNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get timeJustNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String timeMinutesAgo(int count);

  /// No description provided for @timeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String timeHoursAgo(int count);

  /// No description provided for @timeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String timeDaysAgo(int count);

  /// No description provided for @newsWhyThisFeed.
  ///
  /// In en, this message translates to:
  /// **'Why this feed'**
  String get newsWhyThisFeed;

  /// No description provided for @newsInfluenceInterests.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get newsInfluenceInterests;

  /// No description provided for @newsInfluenceLearned.
  ///
  /// In en, this message translates to:
  /// **'Your marks'**
  String get newsInfluenceLearned;

  /// No description provided for @newsInfluenceRecency.
  ///
  /// In en, this message translates to:
  /// **'Freshness: last 7 days'**
  String get newsInfluenceRecency;

  /// No description provided for @newsInfluenceDiversity.
  ///
  /// In en, this message translates to:
  /// **'Diversity: no more than 4 stories per topic in the top 10'**
  String get newsInfluenceDiversity;

  /// No description provided for @newsInfluenceMarks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No marks yet} =1{1 mark} other{{count} marks}}'**
  String newsInfluenceMarks(int count);

  /// No description provided for @newsInfluenceNoMarks.
  ///
  /// In en, this message translates to:
  /// **'Like or dislike stories to tune the feed.'**
  String get newsInfluenceNoMarks;

  /// No description provided for @newsResetAdaptation.
  ///
  /// In en, this message translates to:
  /// **'Reset adaptation'**
  String get newsResetAdaptation;

  /// No description provided for @newsResetAdaptationBody.
  ///
  /// In en, this message translates to:
  /// **'Your likes and dislikes will be cleared. Interests, cached news and other data stay.'**
  String get newsResetAdaptationBody;

  /// No description provided for @newsResetAdaptationConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get newsResetAdaptationConfirm;

  /// No description provided for @newsReasonInterest.
  ///
  /// In en, this message translates to:
  /// **'Matches your interest: {interest}'**
  String newsReasonInterest(String interest);

  /// No description provided for @newsReasonLikedCategory.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You liked 1 story about {category}} other{You liked {count} stories about {category}}}'**
  String newsReasonLikedCategory(int count, String category);

  /// No description provided for @newsReasonDislikedCategory.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You marked 1 {category} story as not interesting} other{You marked {count} {category} stories as not interesting}}'**
  String newsReasonDislikedCategory(int count, String category);

  /// No description provided for @newsReasonMarkedLike.
  ///
  /// In en, this message translates to:
  /// **'You marked this story as interesting'**
  String get newsReasonMarkedLike;

  /// No description provided for @newsReasonMarkedDislike.
  ///
  /// In en, this message translates to:
  /// **'You marked this story as not interesting'**
  String get newsReasonMarkedDislike;

  /// No description provided for @newsReasonFresh.
  ///
  /// In en, this message translates to:
  /// **'Fresh story'**
  String get newsReasonFresh;

  /// No description provided for @newsReasonPublished.
  ///
  /// In en, this message translates to:
  /// **'Published {time}'**
  String newsReasonPublished(String time);

  /// No description provided for @newsLike.
  ///
  /// In en, this message translates to:
  /// **'Interesting'**
  String get newsLike;

  /// No description provided for @newsDislike.
  ///
  /// In en, this message translates to:
  /// **'Not interesting'**
  String get newsDislike;

  /// No description provided for @newsRankUp.
  ///
  /// In en, this message translates to:
  /// **'Up {count}'**
  String newsRankUp(int count);

  /// No description provided for @newsRankDown.
  ///
  /// In en, this message translates to:
  /// **'Down {count}'**
  String newsRankDown(int count);

  /// No description provided for @failureNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection to the server. Check your network and try again.'**
  String get failureNetwork;

  /// No description provided for @failureTimeout.
  ///
  /// In en, this message translates to:
  /// **'The request took too long. Try again.'**
  String get failureTimeout;

  /// No description provided for @failureUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'The API key is missing or invalid.'**
  String get failureUnauthorized;

  /// No description provided for @failureQuota.
  ///
  /// In en, this message translates to:
  /// **'Daily limit reached. Try again in {retryAfter, plural, =1{1 second} other{{retryAfter} seconds}}.'**
  String failureQuota(int retryAfter);

  /// No description provided for @failurePaymentRequired.
  ///
  /// In en, this message translates to:
  /// **'The service balance is insufficient for this request.'**
  String get failurePaymentRequired;

  /// No description provided for @failureServer.
  ///
  /// In en, this message translates to:
  /// **'Server error ({statusCode}). Try again later.'**
  String failureServer(int statusCode);

  /// No description provided for @failureInvalidInput.
  ///
  /// In en, this message translates to:
  /// **'The request contains invalid data.'**
  String get failureInvalidInput;

  /// No description provided for @failureStorage.
  ///
  /// In en, this message translates to:
  /// **'Could not read or save local data.'**
  String get failureStorage;

  /// No description provided for @failureNotFound.
  ///
  /// In en, this message translates to:
  /// **'The requested data was not found.'**
  String get failureNotFound;

  /// No description provided for @failureUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The data source is temporarily unavailable.'**
  String get failureUnavailable;

  /// No description provided for @failureUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get failureUnknown;

  /// No description provided for @tarotMajor0Name.
  ///
  /// In en, this message translates to:
  /// **'The Fool'**
  String get tarotMajor0Name;

  /// No description provided for @tarotMajor0Meaning.
  ///
  /// In en, this message translates to:
  /// **'A fresh start, curiosity and trusting the unknown.'**
  String get tarotMajor0Meaning;

  /// No description provided for @tarotMajor1Name.
  ///
  /// In en, this message translates to:
  /// **'The Magician'**
  String get tarotMajor1Name;

  /// No description provided for @tarotMajor1Meaning.
  ///
  /// In en, this message translates to:
  /// **'Willpower, skill and turning ideas into action.'**
  String get tarotMajor1Meaning;

  /// No description provided for @tarotMajor2Name.
  ///
  /// In en, this message translates to:
  /// **'The High Priestess'**
  String get tarotMajor2Name;

  /// No description provided for @tarotMajor2Meaning.
  ///
  /// In en, this message translates to:
  /// **'Intuition, inner knowledge and quiet observation.'**
  String get tarotMajor2Meaning;

  /// No description provided for @tarotMajor3Name.
  ///
  /// In en, this message translates to:
  /// **'The Empress'**
  String get tarotMajor3Name;

  /// No description provided for @tarotMajor3Meaning.
  ///
  /// In en, this message translates to:
  /// **'Care, abundance and creative growth.'**
  String get tarotMajor3Meaning;

  /// No description provided for @tarotMajor4Name.
  ///
  /// In en, this message translates to:
  /// **'The Emperor'**
  String get tarotMajor4Name;

  /// No description provided for @tarotMajor4Meaning.
  ///
  /// In en, this message translates to:
  /// **'Structure, authority and steady control.'**
  String get tarotMajor4Meaning;

  /// No description provided for @tarotMajor5Name.
  ///
  /// In en, this message translates to:
  /// **'The Hierophant'**
  String get tarotMajor5Name;

  /// No description provided for @tarotMajor5Meaning.
  ///
  /// In en, this message translates to:
  /// **'Tradition, learning and shared values.'**
  String get tarotMajor5Meaning;

  /// No description provided for @tarotMajor6Name.
  ///
  /// In en, this message translates to:
  /// **'The Lovers'**
  String get tarotMajor6Name;

  /// No description provided for @tarotMajor6Meaning.
  ///
  /// In en, this message translates to:
  /// **'Connection, choice and honest attraction.'**
  String get tarotMajor6Meaning;

  /// No description provided for @tarotMajor7Name.
  ///
  /// In en, this message translates to:
  /// **'The Chariot'**
  String get tarotMajor7Name;

  /// No description provided for @tarotMajor7Meaning.
  ///
  /// In en, this message translates to:
  /// **'Determination, momentum and moving forward.'**
  String get tarotMajor7Meaning;

  /// No description provided for @tarotMajor8Name.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get tarotMajor8Name;

  /// No description provided for @tarotMajor8Meaning.
  ///
  /// In en, this message translates to:
  /// **'Courage, patience and gentle inner strength.'**
  String get tarotMajor8Meaning;

  /// No description provided for @tarotMajor9Name.
  ///
  /// In en, this message translates to:
  /// **'The Hermit'**
  String get tarotMajor9Name;

  /// No description provided for @tarotMajor9Meaning.
  ///
  /// In en, this message translates to:
  /// **'Solitude, reflection and seeking your own truth.'**
  String get tarotMajor9Meaning;

  /// No description provided for @tarotMajor10Name.
  ///
  /// In en, this message translates to:
  /// **'Wheel of Fortune'**
  String get tarotMajor10Name;

  /// No description provided for @tarotMajor10Meaning.
  ///
  /// In en, this message translates to:
  /// **'Change, cycles and a turning point.'**
  String get tarotMajor10Meaning;

  /// No description provided for @tarotMajor11Name.
  ///
  /// In en, this message translates to:
  /// **'Justice'**
  String get tarotMajor11Name;

  /// No description provided for @tarotMajor11Meaning.
  ///
  /// In en, this message translates to:
  /// **'Balance, fairness and clear responsibility.'**
  String get tarotMajor11Meaning;

  /// No description provided for @tarotMajor12Name.
  ///
  /// In en, this message translates to:
  /// **'The Hanged Man'**
  String get tarotMajor12Name;

  /// No description provided for @tarotMajor12Meaning.
  ///
  /// In en, this message translates to:
  /// **'A pause, a new perspective and letting go.'**
  String get tarotMajor12Meaning;

  /// No description provided for @tarotMajor13Name.
  ///
  /// In en, this message translates to:
  /// **'Death'**
  String get tarotMajor13Name;

  /// No description provided for @tarotMajor13Meaning.
  ///
  /// In en, this message translates to:
  /// **'Ending, transformation and making room for renewal.'**
  String get tarotMajor13Meaning;

  /// No description provided for @tarotMajor14Name.
  ///
  /// In en, this message translates to:
  /// **'Temperance'**
  String get tarotMajor14Name;

  /// No description provided for @tarotMajor14Meaning.
  ///
  /// In en, this message translates to:
  /// **'Moderation, patience and blending opposites.'**
  String get tarotMajor14Meaning;

  /// No description provided for @tarotMajor15Name.
  ///
  /// In en, this message translates to:
  /// **'The Devil'**
  String get tarotMajor15Name;

  /// No description provided for @tarotMajor15Meaning.
  ///
  /// In en, this message translates to:
  /// **'Attachment, temptation and facing a limit.'**
  String get tarotMajor15Meaning;

  /// No description provided for @tarotMajor16Name.
  ///
  /// In en, this message translates to:
  /// **'The Tower'**
  String get tarotMajor16Name;

  /// No description provided for @tarotMajor16Meaning.
  ///
  /// In en, this message translates to:
  /// **'Sudden change, disruption and rebuilding.'**
  String get tarotMajor16Meaning;

  /// No description provided for @tarotMajor17Name.
  ///
  /// In en, this message translates to:
  /// **'The Star'**
  String get tarotMajor17Name;

  /// No description provided for @tarotMajor17Meaning.
  ///
  /// In en, this message translates to:
  /// **'Hope, healing and quiet inspiration.'**
  String get tarotMajor17Meaning;

  /// No description provided for @tarotMajor18Name.
  ///
  /// In en, this message translates to:
  /// **'The Moon'**
  String get tarotMajor18Name;

  /// No description provided for @tarotMajor18Meaning.
  ///
  /// In en, this message translates to:
  /// **'Uncertainty, dreams and listening to intuition.'**
  String get tarotMajor18Meaning;

  /// No description provided for @tarotMajor19Name.
  ///
  /// In en, this message translates to:
  /// **'The Sun'**
  String get tarotMajor19Name;

  /// No description provided for @tarotMajor19Meaning.
  ///
  /// In en, this message translates to:
  /// **'Joy, clarity and visible success.'**
  String get tarotMajor19Meaning;

  /// No description provided for @tarotMajor20Name.
  ///
  /// In en, this message translates to:
  /// **'Judgement'**
  String get tarotMajor20Name;

  /// No description provided for @tarotMajor20Meaning.
  ///
  /// In en, this message translates to:
  /// **'Awakening, reckoning and a new calling.'**
  String get tarotMajor20Meaning;

  /// No description provided for @tarotMajor21Name.
  ///
  /// In en, this message translates to:
  /// **'The World'**
  String get tarotMajor21Name;

  /// No description provided for @tarotMajor21Meaning.
  ///
  /// In en, this message translates to:
  /// **'Completion, wholeness and a wider perspective.'**
  String get tarotMajor21Meaning;

  /// No description provided for @tarotRankAceName.
  ///
  /// In en, this message translates to:
  /// **'Ace'**
  String get tarotRankAceName;

  /// No description provided for @tarotRankAceMeaning.
  ///
  /// In en, this message translates to:
  /// **'a new beginning'**
  String get tarotRankAceMeaning;

  /// No description provided for @tarotRankTwoName.
  ///
  /// In en, this message translates to:
  /// **'Two'**
  String get tarotRankTwoName;

  /// No description provided for @tarotRankTwoMeaning.
  ///
  /// In en, this message translates to:
  /// **'a choice or balance'**
  String get tarotRankTwoMeaning;

  /// No description provided for @tarotRankThreeName.
  ///
  /// In en, this message translates to:
  /// **'Three'**
  String get tarotRankThreeName;

  /// No description provided for @tarotRankThreeMeaning.
  ///
  /// In en, this message translates to:
  /// **'growth and first results'**
  String get tarotRankThreeMeaning;

  /// No description provided for @tarotRankFourName.
  ///
  /// In en, this message translates to:
  /// **'Four'**
  String get tarotRankFourName;

  /// No description provided for @tarotRankFourMeaning.
  ///
  /// In en, this message translates to:
  /// **'stability and a pause'**
  String get tarotRankFourMeaning;

  /// No description provided for @tarotRankFiveName.
  ///
  /// In en, this message translates to:
  /// **'Five'**
  String get tarotRankFiveName;

  /// No description provided for @tarotRankFiveMeaning.
  ///
  /// In en, this message translates to:
  /// **'conflict and change'**
  String get tarotRankFiveMeaning;

  /// No description provided for @tarotRankSixName.
  ///
  /// In en, this message translates to:
  /// **'Six'**
  String get tarotRankSixName;

  /// No description provided for @tarotRankSixMeaning.
  ///
  /// In en, this message translates to:
  /// **'harmony and movement'**
  String get tarotRankSixMeaning;

  /// No description provided for @tarotRankSevenName.
  ///
  /// In en, this message translates to:
  /// **'Seven'**
  String get tarotRankSevenName;

  /// No description provided for @tarotRankSevenMeaning.
  ///
  /// In en, this message translates to:
  /// **'a test and assessment'**
  String get tarotRankSevenMeaning;

  /// No description provided for @tarotRankEightName.
  ///
  /// In en, this message translates to:
  /// **'Eight'**
  String get tarotRankEightName;

  /// No description provided for @tarotRankEightMeaning.
  ///
  /// In en, this message translates to:
  /// **'movement and speed'**
  String get tarotRankEightMeaning;

  /// No description provided for @tarotRankNineName.
  ///
  /// In en, this message translates to:
  /// **'Nine'**
  String get tarotRankNineName;

  /// No description provided for @tarotRankNineMeaning.
  ///
  /// In en, this message translates to:
  /// **'near completion'**
  String get tarotRankNineMeaning;

  /// No description provided for @tarotRankTenName.
  ///
  /// In en, this message translates to:
  /// **'Ten'**
  String get tarotRankTenName;

  /// No description provided for @tarotRankTenMeaning.
  ///
  /// In en, this message translates to:
  /// **'the end of a cycle'**
  String get tarotRankTenMeaning;

  /// No description provided for @tarotRankPageName.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get tarotRankPageName;

  /// No description provided for @tarotRankPageMeaning.
  ///
  /// In en, this message translates to:
  /// **'curiosity and a first step'**
  String get tarotRankPageMeaning;

  /// No description provided for @tarotRankKnightName.
  ///
  /// In en, this message translates to:
  /// **'Knight'**
  String get tarotRankKnightName;

  /// No description provided for @tarotRankKnightMeaning.
  ///
  /// In en, this message translates to:
  /// **'action and pursuit'**
  String get tarotRankKnightMeaning;

  /// No description provided for @tarotRankQueenName.
  ///
  /// In en, this message translates to:
  /// **'Queen'**
  String get tarotRankQueenName;

  /// No description provided for @tarotRankQueenMeaning.
  ///
  /// In en, this message translates to:
  /// **'care and maturity'**
  String get tarotRankQueenMeaning;

  /// No description provided for @tarotRankKingName.
  ///
  /// In en, this message translates to:
  /// **'King'**
  String get tarotRankKingName;

  /// No description provided for @tarotRankKingMeaning.
  ///
  /// In en, this message translates to:
  /// **'mastery and control'**
  String get tarotRankKingMeaning;

  /// No description provided for @tarotSuitWandsName.
  ///
  /// In en, this message translates to:
  /// **'Wands'**
  String get tarotSuitWandsName;

  /// No description provided for @tarotSuitWandsTheme.
  ///
  /// In en, this message translates to:
  /// **'energy, will and action'**
  String get tarotSuitWandsTheme;

  /// No description provided for @tarotSuitCupsName.
  ///
  /// In en, this message translates to:
  /// **'Cups'**
  String get tarotSuitCupsName;

  /// No description provided for @tarotSuitCupsTheme.
  ///
  /// In en, this message translates to:
  /// **'feelings, relationships and inspiration'**
  String get tarotSuitCupsTheme;

  /// No description provided for @tarotSuitSwordsName.
  ///
  /// In en, this message translates to:
  /// **'Swords'**
  String get tarotSuitSwordsName;

  /// No description provided for @tarotSuitSwordsTheme.
  ///
  /// In en, this message translates to:
  /// **'thoughts, decisions and conflict'**
  String get tarotSuitSwordsTheme;

  /// No description provided for @tarotSuitPentaclesName.
  ///
  /// In en, this message translates to:
  /// **'Pentacles'**
  String get tarotSuitPentaclesName;

  /// No description provided for @tarotSuitPentaclesTheme.
  ///
  /// In en, this message translates to:
  /// **'money, work and the material world'**
  String get tarotSuitPentaclesTheme;

  /// No description provided for @affirmation0.
  ///
  /// In en, this message translates to:
  /// **'Today is enough. Start with one small step.'**
  String get affirmation0;

  /// No description provided for @affirmation1.
  ///
  /// In en, this message translates to:
  /// **'You can move slowly and still arrive.'**
  String get affirmation1;

  /// No description provided for @affirmation2.
  ///
  /// In en, this message translates to:
  /// **'Choose what gives you energy, not what drains it.'**
  String get affirmation2;

  /// No description provided for @affirmation3.
  ///
  /// In en, this message translates to:
  /// **'A calm mind makes better decisions.'**
  String get affirmation3;

  /// No description provided for @affirmation4.
  ///
  /// In en, this message translates to:
  /// **'One honest conversation can change the day.'**
  String get affirmation4;

  /// No description provided for @affirmation5.
  ///
  /// In en, this message translates to:
  /// **'Rest is part of progress.'**
  String get affirmation5;

  /// No description provided for @affirmation6.
  ///
  /// In en, this message translates to:
  /// **'Say no to what distracts you from what matters.'**
  String get affirmation6;

  /// No description provided for @affirmation7.
  ///
  /// In en, this message translates to:
  /// **'You do not have to carry everything at once.'**
  String get affirmation7;

  /// No description provided for @affirmation8.
  ///
  /// In en, this message translates to:
  /// **'Notice one good thing and let it grow.'**
  String get affirmation8;

  /// No description provided for @affirmation9.
  ///
  /// In en, this message translates to:
  /// **'Your pace is the right pace for you.'**
  String get affirmation9;

  /// No description provided for @affirmation10.
  ///
  /// In en, this message translates to:
  /// **'Ask for help before you are exhausted.'**
  String get affirmation10;

  /// No description provided for @affirmation11.
  ///
  /// In en, this message translates to:
  /// **'Finish one thing before starting three.'**
  String get affirmation11;

  /// No description provided for @entertainmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get entertainmentTitle;

  /// No description provided for @entertainmentToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get entertainmentToday;

  /// No description provided for @entertainmentDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Entertainment only. Not a prediction, advice or real news.'**
  String get entertainmentDisclaimer;

  /// No description provided for @entertainmentRules.
  ///
  /// In en, this message translates to:
  /// **'Rules'**
  String get entertainmentRules;

  /// No description provided for @entertainmentRulesBody.
  ///
  /// In en, this message translates to:
  /// **'One horoscope, affirmation, tarot card and dice value per day. Results cannot be repeated and history is not stored. New results appear tomorrow.'**
  String get entertainmentRulesBody;

  /// No description provided for @entertainmentSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the result.'**
  String get entertainmentSaveFailed;

  /// No description provided for @horoscopeTitle.
  ///
  /// In en, this message translates to:
  /// **'Horoscope'**
  String get horoscopeTitle;

  /// No description provided for @horoscopeDemo.
  ///
  /// In en, this message translates to:
  /// **'Demo'**
  String get horoscopeDemo;

  /// No description provided for @horoscopeDemoDateNote.
  ///
  /// In en, this message translates to:
  /// **'Demo data does not follow the selected date.'**
  String get horoscopeDemoDateNote;

  /// No description provided for @horoscopeThemeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get horoscopeThemeLabel;

  /// No description provided for @horoscopeEnergy.
  ///
  /// In en, this message translates to:
  /// **'{rating}/5 energy'**
  String horoscopeEnergy(int rating);

  /// No description provided for @horoscopeLuckyColor.
  ///
  /// In en, this message translates to:
  /// **'Lucky colour: {value}'**
  String horoscopeLuckyColor(String value);

  /// No description provided for @horoscopeLuckyNumber.
  ///
  /// In en, this message translates to:
  /// **'Lucky number: {value}'**
  String horoscopeLuckyNumber(int value);

  /// No description provided for @horoscopeCompatible.
  ///
  /// In en, this message translates to:
  /// **'Compatible sign: {value}'**
  String horoscopeCompatible(String value);

  /// No description provided for @horoscopeMoon.
  ///
  /// In en, this message translates to:
  /// **'Moon: {value}'**
  String horoscopeMoon(String value);

  /// No description provided for @horoscopeTranslationFallback.
  ///
  /// In en, this message translates to:
  /// **'Translation unavailable — showing the English text.'**
  String get horoscopeTranslationFallback;

  /// No description provided for @horoscopeAttribution.
  ///
  /// In en, this message translates to:
  /// **'Powered by FreeHoroscopeAPI'**
  String get horoscopeAttribution;

  /// No description provided for @affirmationTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily affirmation'**
  String get affirmationTitle;

  /// No description provided for @tarotTitle.
  ///
  /// In en, this message translates to:
  /// **'Tarot'**
  String get tarotTitle;

  /// No description provided for @tarotChooseCard.
  ///
  /// In en, this message translates to:
  /// **'Choose one card'**
  String get tarotChooseCard;

  /// No description provided for @tarotCardOfDay.
  ///
  /// In en, this message translates to:
  /// **'Card of the day'**
  String get tarotCardOfDay;

  /// No description provided for @tarotAlreadyDrawn.
  ///
  /// In en, this message translates to:
  /// **'Today\'s card is already drawn. A new card appears tomorrow.'**
  String get tarotAlreadyDrawn;

  /// No description provided for @tarotRevealTitle.
  ///
  /// In en, this message translates to:
  /// **'Your card'**
  String get tarotRevealTitle;

  /// No description provided for @tarotOpenDetails.
  ///
  /// In en, this message translates to:
  /// **'Open the full card'**
  String get tarotOpenDetails;

  /// No description provided for @tarotUpright.
  ///
  /// In en, this message translates to:
  /// **'Upright'**
  String get tarotUpright;

  /// No description provided for @tarotFaceDownCard.
  ///
  /// In en, this message translates to:
  /// **'Face-down card {index}'**
  String tarotFaceDownCard(int index);

  /// No description provided for @diceTitle.
  ///
  /// In en, this message translates to:
  /// **'Dice'**
  String get diceTitle;

  /// No description provided for @diceRoll.
  ///
  /// In en, this message translates to:
  /// **'Roll the dice'**
  String get diceRoll;

  /// No description provided for @diceRolling.
  ///
  /// In en, this message translates to:
  /// **'Rolling…'**
  String get diceRolling;

  /// No description provided for @diceDayNumber.
  ///
  /// In en, this message translates to:
  /// **'Day\'s number: {value}'**
  String diceDayNumber(int value);

  /// No description provided for @diceAlreadyRolled.
  ///
  /// In en, this message translates to:
  /// **'Today\'s number is already rolled. A new number appears tomorrow.'**
  String get diceAlreadyRolled;

  /// No description provided for @tarotMinorName.
  ///
  /// In en, this message translates to:
  /// **'{rank} of {suit}'**
  String tarotMinorName(String rank, String suit);

  /// No description provided for @tarotMinorMeaning.
  ///
  /// In en, this message translates to:
  /// **'A theme of {rankMeaning} in {suitTheme}.'**
  String tarotMinorMeaning(String rankMeaning, String suitTheme);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
