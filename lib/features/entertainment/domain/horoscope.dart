import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/domain/zodiac_sign.dart';
import 'package:flutter/foundation.dart';

@immutable
final class Horoscope {
  const Horoscope({
    required this.sign,
    required this.date,
    required this.language,
    required this.prediction,
    required this.fetchedAt,
    required this.translationFallback,
    this.period = 'daily',
  });

  final ZodiacSign sign;
  final DateOnly date;
  final String language;
  final String prediction;
  final DateTime fetchedAt;
  final bool translationFallback;
  final String period;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'sign': sign.name,
      'date': date.iso,
      'language': language,
      'prediction': prediction,
      'fetchedAt': fetchedAt.toUtc().toIso8601String(),
      'translationFallback': translationFallback,
      'period': period,
    };
  }

  factory Horoscope.fromJson(Map<String, dynamic> json) {
    final sign = json['sign'];
    final date = json['date'];
    final language = json['language'];
    final prediction = json['prediction'];
    final fetchedAt = json['fetchedAt'];
    final translationFallback = json['translationFallback'];
    final period = json['period'];

    final parsedSign = sign is String ? _signByName(sign) : null;
    final parsedDate = date is String ? DateOnly.tryParse(date) : null;
    final parsedFetchedAt = fetchedAt is String
        ? DateTime.tryParse(fetchedAt)
        : null;

    if (parsedSign == null ||
        parsedDate == null ||
        language is! String ||
        prediction is! String ||
        prediction.trim().isEmpty ||
        parsedFetchedAt == null ||
        translationFallback is! bool) {
      throw const FormatException('Invalid horoscope');
    }

    return Horoscope(
      sign: parsedSign,
      date: parsedDate,
      language: language,
      prediction: prediction,
      fetchedAt: parsedFetchedAt.toUtc(),
      translationFallback: translationFallback,
      period: period is String && period.isNotEmpty ? period : 'daily',
    );
  }

  static ZodiacSign? _signByName(String name) {
    for (final sign in ZodiacSign.values) {
      if (sign.name == name) {
        return sign;
      }
    }
    return null;
  }

  @override
  bool operator ==(Object other) {
    return other is Horoscope &&
        other.sign == sign &&
        other.date == date &&
        other.language == language &&
        other.prediction == prediction &&
        other.fetchedAt == fetchedAt &&
        other.translationFallback == translationFallback &&
        other.period == period;
  }

  @override
  int get hashCode => Object.hash(
    sign,
    date,
    language,
    prediction,
    fetchedAt,
    translationFallback,
    period,
  );
}
