import 'package:day_board/features/calendar/domain/calendar_event.dart';

const int maxEventTitleLength = 120;
const int maxEventDescriptionLength = 500;
const int minutesPerDay = 24 * 60;

enum EventValidationError {
  titleRequired,
  titleTooLong,
  descriptionTooLong,
  endWithoutStart,
  endNotAfterStart,
  timeOutOfRange,
}

List<EventValidationError> validateCalendarEvent(CalendarEventDraft draft) {
  final errors = <EventValidationError>[];
  final title = draft.title.trim();

  if (title.isEmpty) {
    errors.add(EventValidationError.titleRequired);
  }
  if (title.length > maxEventTitleLength) {
    errors.add(EventValidationError.titleTooLong);
  }
  if (draft.description.trim().length > maxEventDescriptionLength) {
    errors.add(EventValidationError.descriptionTooLong);
  }

  final start = draft.startMinutes;
  final end = draft.endMinutes;
  if (start == null && end != null) {
    errors.add(EventValidationError.endWithoutStart);
  }
  if ((start != null && (start < 0 || start >= minutesPerDay)) ||
      (end != null && (end < 0 || end >= minutesPerDay))) {
    errors.add(EventValidationError.timeOutOfRange);
  }
  if (start != null && end != null && end <= start) {
    errors.add(EventValidationError.endNotAfterStart);
  }

  return errors;
}
