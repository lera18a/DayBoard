import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/features/calendar/domain/calendar_event.dart';
import 'package:fpdart/fpdart.dart';

abstract interface class CalendarRepository {
  Future<Either<AppFailure, List<CalendarEvent>>> readAll();

  Future<Either<AppFailure, Unit>> saveAll(List<CalendarEvent> events);
}
