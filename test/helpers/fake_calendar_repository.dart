import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/features/calendar/domain/calendar_event.dart';
import 'package:day_board/features/calendar/domain/calendar_repository.dart';
import 'package:fpdart/fpdart.dart';

final class FakeCalendarRepository implements CalendarRepository {
  FakeCalendarRepository({List<CalendarEvent>? events})
    : events = List<CalendarEvent>.of(events ?? const <CalendarEvent>[]);

  List<CalendarEvent> events;
  AppFailure? readFailure;
  AppFailure? saveFailure;
  int readCalls = 0;
  int saveCalls = 0;

  @override
  Future<Either<AppFailure, List<CalendarEvent>>> readAll() async {
    readCalls += 1;
    final failure = readFailure;
    if (failure != null) {
      return Left<AppFailure, List<CalendarEvent>>(failure);
    }
    return Right<AppFailure, List<CalendarEvent>>(
      List<CalendarEvent>.unmodifiable(events),
    );
  }

  @override
  Future<Either<AppFailure, Unit>> saveAll(List<CalendarEvent> events) async {
    saveCalls += 1;
    final failure = saveFailure;
    if (failure != null) {
      return Left<AppFailure, Unit>(failure);
    }
    this.events = List<CalendarEvent>.of(events);
    return const Right<AppFailure, Unit>(unit);
  }
}
