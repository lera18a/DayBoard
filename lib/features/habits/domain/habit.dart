import 'package:day_board/core/domain/date_only.dart';
import 'package:flutter/foundation.dart';

/// A daily habit with a set of completed local dates.
@immutable
final class Habit {
  Habit({
    required this.id,
    required this.title,
    required this.createdAt,
    required Set<DateOnly> completions,
  }) : completions = Set<DateOnly>.unmodifiable(completions);

  final String id;
  final String title;
  final DateOnly createdAt;
  final Set<DateOnly> completions;

  bool isCompleted(DateOnly date) => completions.contains(date);

  Habit toggle(DateOnly date) {
    final updated = <DateOnly>{...completions};
    if (!updated.remove(date)) {
      updated.add(date);
    }
    return Habit(
      id: id,
      title: title,
      createdAt: createdAt,
      completions: updated,
    );
  }

  Habit rename(String newTitle) {
    return Habit(
      id: id,
      title: newTitle.trim(),
      createdAt: createdAt,
      completions: completions,
    );
  }

  /// Number of consecutive completed days ending on the latest completion on
  /// or before [selectedDate]. Returns 0 when there is no such completion.
  int streakOn(DateOnly selectedDate) {
    DateOnly? latest;
    for (final date in completions) {
      if (!date.isAfter(selectedDate) &&
          (latest == null || date.isAfter(latest))) {
        latest = date;
      }
    }
    if (latest == null) {
      return 0;
    }

    var streak = 0;
    var cursor = latest;
    while (completions.contains(cursor)) {
      streak += 1;
      cursor = cursor.addDays(-1);
    }
    return streak;
  }

  List<HabitHistoryEntry> historyEndingOn(
    DateOnly selectedDate, {
    int days = 30,
  }) {
    if (days <= 0) {
      return const <HabitHistoryEntry>[];
    }
    final start = selectedDate.addDays(-(days - 1));
    return List<HabitHistoryEntry>.generate(days, (index) {
      final date = start.addDays(index);
      return HabitHistoryEntry(date: date, completed: isCompleted(date));
    });
  }

  Map<String, dynamic> toJson() {
    final completedDates = completions.map((date) => date.iso).toList()..sort();
    return <String, dynamic>{
      'id': id,
      'title': title,
      'createdAt': createdAt.iso,
      'completions': completedDates,
    };
  }

  factory Habit.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final createdAt = json['createdAt'];
    final completions = json['completions'];
    if (id is! String ||
        id.isEmpty ||
        title is! String ||
        createdAt is! String ||
        completions is! List) {
      throw const FormatException('Invalid habit document');
    }

    final parsedCompletions = <DateOnly>{};
    for (final rawDate in completions) {
      if (rawDate is String) {
        parsedCompletions.add(DateOnly.parse(rawDate));
      }
    }

    return Habit(
      id: id,
      title: title,
      createdAt: DateOnly.parse(createdAt),
      completions: parsedCompletions,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is Habit &&
        other.id == id &&
        other.title == title &&
        other.createdAt == createdAt &&
        setEquals(other.completions, completions);
  }

  @override
  int get hashCode {
    final dates = completions.map((date) => date.iso).toList()..sort();
    return Object.hash(id, title, createdAt, Object.hashAll(dates));
  }

  @override
  String toString() => 'Habit($id, $title, ${completions.length} marks)';
}

@immutable
final class HabitHistoryEntry {
  const HabitHistoryEntry({required this.date, required this.completed});

  final DateOnly date;
  final bool completed;
}
