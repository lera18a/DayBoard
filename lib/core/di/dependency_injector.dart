import 'package:day_board/core/config/app_config.dart';
import 'package:day_board/core/network/dio_http_client.dart';
import 'package:day_board/core/settings/locale_repository.dart';
import 'package:day_board/core/settings/theme_mode_repository.dart';
import 'package:day_board/core/shared/day_selection/local_selected_day_repository.dart';
import 'package:day_board/core/shared/day_selection/selected_day_repository.dart';
import 'package:day_board/core/storage/shared_preferences_store.dart';
import 'package:day_board/core/storage/versioned_document.dart';
import 'package:day_board/core/utils/clock.dart';
import 'package:day_board/core/utils/id_generator.dart';
import 'package:day_board/features/calendar/data/local_calendar_repository.dart';
import 'package:day_board/features/calendar/domain/calendar_repository.dart';
import 'package:day_board/features/entertainment/data/backend_horoscope_client.dart';
import 'package:day_board/features/entertainment/data/local_entertainment_repository.dart';
import 'package:day_board/features/entertainment/data/local_horoscope_cache.dart';
import 'package:day_board/features/entertainment/domain/entertainment_repository.dart';
import 'package:day_board/features/entertainment/domain/horoscope_source.dart';
import 'package:day_board/features/habits/data/local_habit_repository.dart';
import 'package:day_board/features/habits/domain/habit_repository.dart';
import 'package:day_board/features/news/data/currents_api_client.dart';
import 'package:day_board/features/news/data/local_news_marks_repository.dart';
import 'package:day_board/features/news/data/news_repository_impl.dart';
import 'package:day_board/features/news/domain/news_marks_repository.dart';
import 'package:day_board/features/news/domain/news_repository.dart';
import 'package:day_board/features/profile/data/local_profile_repository.dart';
import 'package:day_board/features/profile/domain/profile_repository.dart';

/// Composition root for repositories and shared infrastructure.
final class DependencyInjector {
  DependencyInjector._({
    required this.config,
    required this.clock,
    required this.documents,
    required this.themeModeRepository,
    required this.localeRepository,
    required this.idGenerator,
    required this.profileRepository,
    required this.calendarRepository,
    required this.habitRepository,
    required this.newsRepository,
    required this.newsMarksRepository,
    required this.selectedDayRepository,
    required this.entertainmentRepository,
    required this.horoscopeCacheRepository,
    required this.horoscopeSource,
  });

  final AppConfig config;
  final Clock clock;
  final VersionedDocumentStore documents;
  final ThemeModeRepository themeModeRepository;
  final LocaleRepository localeRepository;
  final IdGenerator idGenerator;
  final ProfileRepository profileRepository;
  final CalendarRepository calendarRepository;
  final HabitRepository habitRepository;
  final NewsRepository newsRepository;
  final NewsMarksRepository newsMarksRepository;
  final SelectedDayRepository selectedDayRepository;
  final EntertainmentRepository entertainmentRepository;
  final HoroscopeCacheRepository horoscopeCacheRepository;
  final HoroscopeSource horoscopeSource;

  static Future<DependencyInjector> create() async {
    final store = await SharedPreferencesKeyValueStore.create();
    final documents = VersionedDocumentStore(store);
    const clock = SystemClock();
    final config = AppConfig.fromEnvironment();
    final httpClient = DioHttpClient(config: config);
    final newsRepository = NewsRepositoryImpl(
      client: CurrentsApiClient(httpClient: httpClient, config: config),
      cache: LocalNewsCache(documents),
    );
    return DependencyInjector._(
      config: config,
      clock: clock,
      documents: documents,
      themeModeRepository: LocalThemeModeRepository(store),
      localeRepository: LocalLocaleRepository(store),
      idGenerator: TimestampIdGenerator(clock: clock),
      profileRepository: LocalProfileRepository(documents),
      calendarRepository: LocalCalendarRepository(documents),
      habitRepository: LocalHabitRepository(documents),
      newsRepository: newsRepository,
      newsMarksRepository: LocalNewsMarksRepository(documents),
      selectedDayRepository: LocalSelectedDayRepository(documents),
      entertainmentRepository: LocalEntertainmentRepository(documents),
      horoscopeCacheRepository: LocalHoroscopeCache(documents),
      horoscopeSource: BackendHoroscopeClient(
        httpClient: httpClient,
        config: config,
      ),
    );
  }
}
