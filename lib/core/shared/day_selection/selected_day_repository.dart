import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/date_only.dart';
import 'package:fpdart/fpdart.dart';

abstract interface class SelectedDayRepository {
  Future<Either<AppFailure, DateOnly?>> read();

  Future<Either<AppFailure, Unit>> save(DateOnly date);
}
