import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/features/profile/domain/interest.dart';
import 'package:day_board/features/profile/domain/zodiac_sign.dart';
import 'package:flutter/foundation.dart';

/// Saved personal profile.
@immutable
final class UserProfile {
  UserProfile({
    required this.name,
    required this.birthDate,
    required Set<Interest> interests,
  }) : interests = Set<Interest>.unmodifiable(interests);

  final String name;
  final DateOnly birthDate;
  final Set<Interest> interests;

  ZodiacSign get zodiac => ZodiacSign.fromDate(birthDate);

  int ageOn(DateOnly today) => calculateAge(birthDate, today);

  UserProfile copyWith({
    String? name,
    DateOnly? birthDate,
    Set<Interest>? interests,
  }) {
    return UserProfile(
      name: name ?? this.name,
      birthDate: birthDate ?? this.birthDate,
      interests: interests ?? this.interests,
    );
  }

  Map<String, dynamic> toJson() {
    final interestIds = interests.map((interest) => interest.name).toList()
      ..sort();
    return <String, dynamic>{
      'name': name,
      'birthDate': birthDate.iso,
      'interests': interestIds,
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final name = json['name'];
    final birthDate = json['birthDate'];
    final interests = json['interests'];
    if (name is! String || birthDate is! String || interests is! List) {
      throw const FormatException('Invalid profile document');
    }

    final parsedInterests = <Interest>{};
    for (final id in interests) {
      if (id is String) {
        final interest = Interest.fromId(id);
        if (interest != null) {
          parsedInterests.add(interest);
        }
      }
    }

    return UserProfile(
      name: name,
      birthDate: DateOnly.parse(birthDate),
      interests: parsedInterests,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is UserProfile &&
        other.name == name &&
        other.birthDate == birthDate &&
        setEquals(other.interests, interests);
  }

  @override
  int get hashCode {
    final interestIndexes = interests.map((interest) => interest.index).toList()
      ..sort();
    return Object.hash(name, birthDate, Object.hashAll(interestIndexes));
  }

  @override
  String toString() => 'UserProfile($name, ${birthDate.iso}, $interests)';
}

/// Completed full years between [birthDate] and [today].
int calculateAge(DateOnly birthDate, DateOnly today) {
  var age = today.year - birthDate.year;
  final birthdayNotReached =
      today.month < birthDate.month ||
      (today.month == birthDate.month && today.day < birthDate.day);
  if (birthdayNotReached) {
    age -= 1;
  }
  return age < 0 ? 0 : age;
}
