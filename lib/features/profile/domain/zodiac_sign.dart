import 'package:day_board/core/domain/date_only.dart';

/// Western tropical zodiac sign.
enum ZodiacSign {
  capricorn('♑', 12, 22, 1, 19),
  aquarius('♒', 1, 20, 2, 18),
  pisces('♓', 2, 19, 3, 20),
  aries('♈', 3, 21, 4, 19),
  taurus('♉', 4, 20, 5, 20),
  gemini('♊', 5, 21, 6, 20),
  cancer('♋', 6, 21, 7, 22),
  leo('♌', 7, 23, 8, 22),
  virgo('♍', 8, 23, 9, 22),
  libra('♎', 9, 23, 10, 22),
  scorpio('♏', 10, 23, 11, 21),
  sagittarius('♐', 11, 22, 12, 21);

  const ZodiacSign(
    this.symbol,
    this.startMonth,
    this.startDay,
    this.endMonth,
    this.endDay,
  );

  final String symbol;
  final int startMonth;
  final int startDay;
  final int endMonth;
  final int endDay;

  static ZodiacSign fromDate(DateOnly date) {
    for (final sign in values) {
      if (sign._contains(date)) {
        return sign;
      }
    }
    throw StateError('No zodiac sign for ${date.iso}');
  }

  bool _contains(DateOnly date) {
    if (startMonth <= endMonth) {
      if (date.month == startMonth && date.day >= startDay) {
        return true;
      }
      if (date.month == endMonth && date.day <= endDay) {
        return true;
      }
      return date.month > startMonth && date.month < endMonth;
    }
    // Capricorn spans the end of December and the start of January.
    return (date.month == startMonth && date.day >= startDay) ||
        (date.month == endMonth && date.day <= endDay);
  }
}
