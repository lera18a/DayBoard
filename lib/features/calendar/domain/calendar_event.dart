import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/features/calendar/domain/event_color.dart';
import 'package:flutter/foundation.dart';

/// A single calendar event. Times are local minutes from midnight; all-day
/// events have both times null.
@immutable
final class CalendarEvent {
  const CalendarEvent({
    required this.id,
    required this.title,
    required this.date,
    required this.color,
    this.description = '',
    this.startMinutes,
    this.endMinutes,
  });

  final String id;
  final String title;
  final DateOnly date;
  final EventColor color;
  final String description;
  final int? startMinutes;
  final int? endMinutes;

  bool get isAllDay => startMinutes == null;

  CalendarEventDraft toDraft() {
    return CalendarEventDraft(
      title: title,
      date: date,
      color: color,
      description: description,
      startMinutes: startMinutes,
      endMinutes: endMinutes,
    );
  }

  CalendarEvent copyWith({
    String? title,
    DateOnly? date,
    EventColor? color,
    String? description,
    int? startMinutes,
    int? endMinutes,
    bool clearTimes = false,
  }) {
    return CalendarEvent(
      id: id,
      title: title ?? this.title,
      date: date ?? this.date,
      color: color ?? this.color,
      description: description ?? this.description,
      startMinutes: clearTimes ? null : (startMinutes ?? this.startMinutes),
      endMinutes: clearTimes ? null : (endMinutes ?? this.endMinutes),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'date': date.iso,
      'color': color.name,
      'description': description,
      'startMinutes': startMinutes,
      'endMinutes': endMinutes,
    };
  }

  factory CalendarEvent.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final date = json['date'];
    final color = json['color'];
    final description = json['description'];
    final startMinutes = json['startMinutes'];
    final endMinutes = json['endMinutes'];

    if (id is! String ||
        id.isEmpty ||
        title is! String ||
        date is! String ||
        color is! String ||
        description is! String ||
        (startMinutes != null && startMinutes is! int) ||
        (endMinutes != null && endMinutes is! int)) {
      throw const FormatException('Invalid calendar event');
    }

    final parsedColor = EventColor.fromId(color);
    if (parsedColor == null) {
      throw const FormatException('Unknown event colour');
    }

    return CalendarEvent(
      id: id,
      title: title,
      date: DateOnly.parse(date),
      color: parsedColor,
      description: description,
      startMinutes: startMinutes as int?,
      endMinutes: endMinutes as int?,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CalendarEvent &&
        other.id == id &&
        other.title == title &&
        other.date == date &&
        other.color == color &&
        other.description == description &&
        other.startMinutes == startMinutes &&
        other.endMinutes == endMinutes;
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    date,
    color,
    description,
    startMinutes,
    endMinutes,
  );

  @override
  String toString() => 'CalendarEvent($id, $title, ${date.iso})';
}

@immutable
final class CalendarEventDraft {
  const CalendarEventDraft({
    required this.title,
    required this.date,
    required this.color,
    this.description = '',
    this.startMinutes,
    this.endMinutes,
  });

  final String title;
  final DateOnly date;
  final EventColor color;
  final String description;
  final int? startMinutes;
  final int? endMinutes;

  bool get isAllDay => startMinutes == null;

  CalendarEvent toEvent(String id) {
    return CalendarEvent(
      id: id,
      title: title.trim(),
      date: date,
      color: color,
      description: description.trim(),
      startMinutes: startMinutes,
      endMinutes: endMinutes,
    );
  }
}
