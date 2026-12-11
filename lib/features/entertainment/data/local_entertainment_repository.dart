import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/storage/versioned_document.dart';
import 'package:day_board/features/entertainment/domain/entertainment_repository.dart';
import 'package:day_board/features/entertainment/domain/entertainment_snapshot.dart';
import 'package:fpdart/fpdart.dart';

final class LocalEntertainmentRepository implements EntertainmentRepository {
  const LocalEntertainmentRepository(this._documents);

  static const String _documentKey = 'entertainment';

  final VersionedDocumentStore _documents;

  @override
  Future<Either<AppFailure, EntertainmentSnapshot>> read() async {
    try {
      final document = await _documents.read(_documentKey);
      if (document == null) {
        return const Right<AppFailure, EntertainmentSnapshot>(
          EntertainmentSnapshot(),
        );
      }
      return Right<AppFailure, EntertainmentSnapshot>(
        EntertainmentSnapshot.fromJson(document),
      );
    } on FormatException {
      return const Right<AppFailure, EntertainmentSnapshot>(
        EntertainmentSnapshot(),
      );
    } on Object catch (error, stackTrace) {
      return Left<AppFailure, EntertainmentSnapshot>(
        StorageFailure(cause: error, stackTrace: stackTrace),
      );
    }
  }

  @override
  Future<Either<AppFailure, Unit>> save(
    EntertainmentSnapshot snapshot,
  ) async {
    try {
      await _documents.write(_documentKey, snapshot.toJson());
      return const Right<AppFailure, Unit>(unit);
    } on Object catch (error, stackTrace) {
      return Left<AppFailure, Unit>(
        StorageFailure(cause: error, stackTrace: stackTrace),
      );
    }
  }
}
