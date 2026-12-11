import 'package:day_board/core/config/app_config.dart';
import 'package:day_board/core/storage/shared_preferences_store.dart';
import 'package:day_board/core/storage/versioned_document.dart';
import 'package:day_board/core/utils/clock.dart';
import 'package:day_board/features/profile/data/local_profile_repository.dart';
import 'package:day_board/features/profile/domain/profile_repository.dart';

/// Composition root for repositories and shared infrastructure.
final class DependencyInjector {
  DependencyInjector._({
    required this.config,
    required this.clock,
    required this.documents,
    required this.profileRepository,
  });

  final AppConfig config;
  final Clock clock;
  final VersionedDocumentStore documents;
  final ProfileRepository profileRepository;

  static Future<DependencyInjector> create() async {
    final store = await SharedPreferencesKeyValueStore.create();
    final documents = VersionedDocumentStore(store);
    return DependencyInjector._(
      config: AppConfig.fromEnvironment(),
      clock: const SystemClock(),
      documents: documents,
      profileRepository: LocalProfileRepository(documents),
    );
  }
}
