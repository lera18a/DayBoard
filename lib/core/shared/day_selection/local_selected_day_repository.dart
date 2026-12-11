import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/shared/day_selection/selected_day_repository.dart';
import 'package:day_board/core/storage/versioned_document.dart';
import 'package:fpdart/fpdart.dart';

final class LocalSelectedDayRepository implements SelectedDayRepository {
  const LocalSelectedDayRepository(this._documents);

  static const String _documentKey = 'selected-day';

  final VersionedDocumentStore _documents;

  @override
  Future<Either<AppFailure, DateOnly?>> read() async {
    try {
      final document = await _documents.read(_documentKey);
      final rawDate = document?['date'];
      if (rawDate is! String) {
        return const Right<AppFailure, DateOnly?>(null);
      }
      return Right<AppFailure, DateOnly?>(DateOnly.parse(rawDate));
    } on FormatException {
      return const Right<AppFailure, DateOnly?>(null);
    } on ArgumentError {
      return const Right<AppFailure, DateOnly?>(null);
    } on Object catch (error, stackTrace) {
      return Left<AppFailure, DateOnly?>(
        StorageFailure(cause: error, stackTrace: stackTrace),
      );
    }
  }

  @override
  Future<Either<AppFailure, Unit>> save(DateOnly date) async {
    try {
      await _documents.write(_documentKey, <String, dynamic>{
        'date': date.iso,
      });
      return const Right<AppFailure, Unit>(unit);
    } on Object catch (error, stackTrace) {
      return Left<AppFailure, Unit>(
        StorageFailure(cause: error, stackTrace: stackTrace),
      );
    }
  }
}
