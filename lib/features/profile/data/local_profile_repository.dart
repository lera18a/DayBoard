import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/storage/versioned_document.dart';
import 'package:day_board/features/profile/domain/profile_repository.dart';
import 'package:day_board/features/profile/domain/user_profile.dart';
import 'package:fpdart/fpdart.dart';

final class LocalProfileRepository implements ProfileRepository {
  const LocalProfileRepository(this._documents);

  static const String _documentKey = 'profile';

  final VersionedDocumentStore _documents;

  @override
  Future<Either<AppFailure, UserProfile?>> read() async {
    try {
      final document = await _documents.read(_documentKey);
      if (document == null) {
        return const Right<AppFailure, UserProfile?>(null);
      }
      return Right<AppFailure, UserProfile?>(
        UserProfile.fromJson(document),
      );
    } on FormatException {
      // A corrupt profile should not block the app; onboarding starts again.
      return const Right<AppFailure, UserProfile?>(null);
    } on Object catch (error, stackTrace) {
      return Left<AppFailure, UserProfile?>(
        StorageFailure(cause: error, stackTrace: stackTrace),
      );
    }
  }

  @override
  Future<Either<AppFailure, Unit>> save(UserProfile profile) async {
    try {
      await _documents.write(_documentKey, profile.toJson());
      return const Right<AppFailure, Unit>(unit);
    } on Object catch (error, stackTrace) {
      return Left<AppFailure, Unit>(
        StorageFailure(cause: error, stackTrace: stackTrace),
      );
    }
  }

  @override
  Future<Either<AppFailure, Unit>> clear() async {
    try {
      await _documents.remove(_documentKey);
      return const Right<AppFailure, Unit>(unit);
    } on Object catch (error, stackTrace) {
      return Left<AppFailure, Unit>(
        StorageFailure(cause: error, stackTrace: stackTrace),
      );
    }
  }
}
