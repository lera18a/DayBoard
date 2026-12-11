import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/shared/day_selection/selected_day_repository.dart';
import 'package:fpdart/fpdart.dart';

final class FakeSelectedDayRepository implements SelectedDayRepository {
  FakeSelectedDayRepository({this.storedDate});

  DateOnly? storedDate;
  AppFailure? readFailure;
  AppFailure? saveFailure;
  int readCalls = 0;
  int saveCalls = 0;

  @override
  Future<Either<AppFailure, DateOnly?>> read() async {
    readCalls += 1;
    final failure = readFailure;
    if (failure != null) {
      return Left<AppFailure, DateOnly?>(failure);
    }
    return Right<AppFailure, DateOnly?>(storedDate);
  }

  @override
  Future<Either<AppFailure, Unit>> save(DateOnly date) async {
    saveCalls += 1;
    final failure = saveFailure;
    if (failure != null) {
      return Left<AppFailure, Unit>(failure);
    }
    storedDate = date;
    return const Right<AppFailure, Unit>(unit);
  }
}
