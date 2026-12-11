import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/features/news/domain/news_mark.dart';
import 'package:fpdart/fpdart.dart';

abstract interface class NewsMarksRepository {
  Future<Either<AppFailure, List<NewsMark>>> readAll();

  Future<Either<AppFailure, Unit>> saveAll(List<NewsMark> marks);

  Future<Either<AppFailure, Unit>> clear();
}
