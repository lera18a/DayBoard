import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/features/profile/domain/interest.dart';
import 'package:day_board/features/profile/domain/profile_validation.dart';
import 'package:day_board/features/profile/domain/user_profile.dart';
import 'package:day_board/features/profile/domain/zodiac_sign.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Interest', () {
    test('exposes 12 catalog entries and three defaults', () {
      expect(Interest.values, hasLength(12));
      expect(Interest.defaults, <Interest>{
        Interest.technology,
        Interest.science,
        Interest.entertainment,
      });
    });

    test('parses ids and ignores unknown values', () {
      expect(Interest.fromId('technology'), Interest.technology);
      expect(Interest.fromId('unknown'), isNull);
    });
  });

  group('Zodiac boundaries', () {
    const boundaries = <ZodiacSign, List<(int, int)>>{
      ZodiacSign.capricorn: <(int, int)>[(12, 22), (1, 19)],
      ZodiacSign.aquarius: <(int, int)>[(1, 20), (2, 18)],
      ZodiacSign.pisces: <(int, int)>[(2, 19), (3, 20)],
      ZodiacSign.aries: <(int, int)>[(3, 21), (4, 19)],
      ZodiacSign.taurus: <(int, int)>[(4, 20), (5, 20)],
      ZodiacSign.gemini: <(int, int)>[(5, 21), (6, 20)],
      ZodiacSign.cancer: <(int, int)>[(6, 21), (7, 22)],
      ZodiacSign.leo: <(int, int)>[(7, 23), (8, 22)],
      ZodiacSign.virgo: <(int, int)>[(8, 23), (9, 22)],
      ZodiacSign.libra: <(int, int)>[(9, 23), (10, 22)],
      ZodiacSign.scorpio: <(int, int)>[(10, 23), (11, 21)],
      ZodiacSign.sagittarius: <(int, int)>[(11, 22), (12, 21)],
    };

    for (final entry in boundaries.entries) {
      for (final (month, day) in entry.value) {
        test('maps $month-$day to ${entry.key.name}', () {
          expect(
            ZodiacSign.fromDate(DateOnly(2000, month, day)),
            entry.key,
          );
        });
      }
    }

    test('maps 29 February to Pisces', () {
      expect(ZodiacSign.fromDate(DateOnly(2024, 2, 29)), ZodiacSign.pisces);
    });
  });

  group('Age', () {
    final today = DateOnly(2026, 12, 11);

    test('counts completed years after the birthday', () {
      expect(calculateAge(DateOnly(1996, 3, 5), today), 30);
    });

    test('does not count a birthday that has not arrived', () {
      expect(calculateAge(DateOnly(1996, 12, 20), today), 29);
    });

    test('counts a birthday that is today', () {
      expect(calculateAge(DateOnly(1996, 12, 11), today), 30);
    });

    test('returns zero for a newborn', () {
      expect(calculateAge(today, today), 0);
    });

    test('handles a leap-day birthday', () {
      expect(calculateAge(DateOnly(2000, 2, 29), DateOnly(2026, 2, 28)), 25);
      expect(calculateAge(DateOnly(2000, 2, 29), DateOnly(2026, 3, 1)), 26);
    });
  });

  group('Profile validation', () {
    final today = DateOnly(2026, 12, 11);

    test('requires a birth date', () {
      expect(
        ProfileValidation.validateBirthDate(null, today),
        BirthDateValidationError.required,
      );
    });

    test('rejects future and too old dates', () {
      expect(
        ProfileValidation.validateBirthDate(DateOnly(2027, 1, 1), today),
        BirthDateValidationError.future,
      );
      expect(
        ProfileValidation.validateBirthDate(DateOnly(1899, 12, 31), today),
        BirthDateValidationError.tooOld,
      );
    });

    test('accepts the minimum date and today', () {
      expect(
        ProfileValidation.validateBirthDate(DateOnly(1900, 1, 1), today),
        isNull,
      );
      expect(ProfileValidation.validateBirthDate(today, today), isNull);
    });

    test('limits the name to 60 trimmed characters', () {
      expect(ProfileValidation.validateName('a' * 60), isNull);
      expect(
        ProfileValidation.validateName('a' * 61),
        NameValidationError.tooLong,
      );
      expect(ProfileValidation.validateName('  ${'a' * 60}  '), isNull);
    });
  });

  group('UserProfile', () {
    final profile = UserProfile(
      name: 'Анна',
      birthDate: DateOnly(1996, 12, 11),
      interests: <Interest>{Interest.technology, Interest.food},
    );

    test('calculates the zodiac sign', () {
      expect(profile.zodiac, ZodiacSign.sagittarius);
    });

    test('round-trips through JSON', () {
      final restored = UserProfile.fromJson(profile.toJson());

      expect(restored, profile);
      expect(restored.name, 'Анна');
      expect(restored.birthDate, DateOnly(1996, 12, 11));
    });

    test('ignores unknown interest ids', () {
      final restored = UserProfile.fromJson(<String, dynamic>{
        'name': 'Anna',
        'birthDate': '1996-12-11',
        'interests': <String>['technology', 'unknown'],
      });

      expect(restored.interests, <Interest>{Interest.technology});
    });

    test('rejects an invalid document', () {
      expect(
        () => UserProfile.fromJson(<String, dynamic>{'name': 'Anna'}),
        throwsFormatException,
      );
      expect(
        () => UserProfile.fromJson(<String, dynamic>{
          'name': 'Anna',
          'birthDate': 'not-a-date',
          'interests': <String>[],
        }),
        throwsFormatException,
      );
    });

    test('keeps interests immutable', () {
      expect(
        () => profile.interests.add(Interest.food),
        throwsUnsupportedError,
      );
    });
  });
}
