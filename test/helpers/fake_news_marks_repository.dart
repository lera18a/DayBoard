import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/features/news/domain/news_mark.dart';
import 'package:day_board/features/news/domain/news_marks_repository.dart';
import 'package:fpdart/fpdart.dart';

final class FakeNewsMarksRepository implements NewsMarksRepository {
  FakeNewsMarksRepository({List<NewsMark>? marks})
    : marks = List<NewsMark>.of(marks ?? const <NewsMark>[]);

  List<NewsMark> marks;
  AppFailure? readFailure;
  AppFailure? saveFailure;
  AppFailure? clearFailure;
  int saveCalls = 0;
  int clearCalls = 0;

  @override
  Future<Either<AppFailure, List<NewsMark>>> readAll() async {
    final failure = readFailure;
    if (failure != null) {
      return Left<AppFailure, List<NewsMark>>(failure);
    }
    return Right<AppFailure, List<NewsMark>>(
      List<NewsMark>.unmodifiable(marks),
    );
  }

  @override
  Future<Either<AppFailure, Unit>> saveAll(List<NewsMark> marks) async {
    saveCalls += 1;
    final failure = saveFailure;
    if (failure != null) {
      return Left<AppFailure, Unit>(failure);
    }
    this.marks = List<NewsMark>.of(marks);
    return const Right<AppFailure, Unit>(unit);
  }

  @override
  Future<Either<AppFailure, Unit>> clear() async {
    clearCalls += 1;
    final failure = clearFailure;
    if (failure != null) {
      return Left<AppFailure, Unit>(failure);
    }
    marks = <NewsMark>[];
    return const Right<AppFailure, Unit>(unit);
  }
}
