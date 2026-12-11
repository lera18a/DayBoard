import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/storage/versioned_document.dart';
import 'package:day_board/features/calendar/domain/calendar_event.dart';
import 'package:day_board/features/calendar/domain/calendar_event_validation.dart';
import 'package:day_board/features/calendar/domain/calendar_repository.dart';
import 'package:fpdart/fpdart.dart';

final class LocalCalendarRepository implements CalendarRepository {
  const LocalCalendarRepository(this._documents);

  static const String _documentKey = 'events';

  final VersionedDocumentStore _documents;

  @override
  Future<Either<AppFailure, List<CalendarEvent>>> readAll() async {
    try {
      final document = await _documents.read(_documentKey);
      final rawEvents = document?['events'];
      if (rawEvents is! List) {
        return const Right<AppFailure, List<CalendarEvent>>(
          <CalendarEvent>[],
        );
      }

      final events = <CalendarEvent>[];
      for (final rawEvent in rawEvents) {
        if (rawEvent is! Map) {
          continue;
        }
        try {
          final event = CalendarEvent.fromJson(
            Map<String, dynamic>.from(rawEvent),
          );
          if (validateCalendarEvent(event.toDraft()).isEmpty) {
            events.add(event);
          }
        } on FormatException {
          // Skip one malformed event instead of losing the whole calendar.
        }
      }
      return Right<AppFailure, List<CalendarEvent>>(events);
    } on Object catch (error, stackTrace) {
      return Left<AppFailure, List<CalendarEvent>>(
        StorageFailure(cause: error, stackTrace: stackTrace),
      );
    }
  }

  @override
  Future<Either<AppFailure, Unit>> saveAll(List<CalendarEvent> events) async {
    try {
      await _documents.write(_documentKey, <String, dynamic>{
        'events': events.map((event) => event.toJson()).toList(),
      });
      return const Right<AppFailure, Unit>(unit);
    } on Object catch (error, stackTrace) {
      return Left<AppFailure, Unit>(
        StorageFailure(cause: error, stackTrace: stackTrace),
      );
    }
  }
}
