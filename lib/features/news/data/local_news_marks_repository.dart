import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/storage/versioned_document.dart';
import 'package:day_board/features/news/domain/news_mark.dart';
import 'package:day_board/features/news/domain/news_marks_repository.dart';
import 'package:fpdart/fpdart.dart';

final class LocalNewsMarksRepository implements NewsMarksRepository {
  const LocalNewsMarksRepository(this._documents);

  static const String _documentKey = 'news-marks';

  final VersionedDocumentStore _documents;

  @override
  Future<Either<AppFailure, List<NewsMark>>> readAll() async {
    try {
      final document = await _documents.read(_documentKey);
      final rawMarks = document?['marks'];
      if (rawMarks is! List) {
        return const Right<AppFailure, List<NewsMark>>(<NewsMark>[]);
      }

      final marks = <NewsMark>[];
      for (final rawMark in rawMarks) {
        if (rawMark is! Map) {
          continue;
        }
        try {
          marks.add(NewsMark.fromJson(Map<String, dynamic>.from(rawMark)));
        } on FormatException {
          // Skip one malformed mark and keep the rest.
        }
      }
      return Right<AppFailure, List<NewsMark>>(marks);
    } on Object catch (error, stackTrace) {
      return Left<AppFailure, List<NewsMark>>(
        StorageFailure(cause: error, stackTrace: stackTrace),
      );
    }
  }

  @override
  Future<Either<AppFailure, Unit>> saveAll(List<NewsMark> marks) async {
    try {
      await _documents.write(_documentKey, <String, dynamic>{
        'marks': marks.map((mark) => mark.toJson()).toList(),
      });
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
