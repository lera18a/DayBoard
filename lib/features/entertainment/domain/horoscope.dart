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
    required this.theme,
    required this.rating,
    required this.luckyColor,
    required this.luckyNumber,
    required this.compatibleSign,
    required this.moonPhase,
    required this.moonPhaseEffect,
    required this.fetchedAt,
    required this.isDemo,
    required this.translationFallback,
  });

  final ZodiacSign sign;
  final DateOnly date;
  final String language;
  final String prediction;
  final String theme;
  final int rating;
  final String luckyColor;
  final int luckyNumber;
  final String compatibleSign;
  final String moonPhase;
  final String moonPhaseEffect;
  final DateTime fetchedAt;
  final bool isDemo;
  final bool translationFallback;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'sign': sign.name,
      'date': date.iso,
      'language': language,
      'prediction': prediction,
      'theme': theme,
      'rating': rating,
      'luckyColor': luckyColor,
      'luckyNumber': luckyNumber,
      'compatibleSign': compatibleSign,
      'moonPhase': moonPhase,
      'moonPhaseEffect': moonPhaseEffect,
      'fetchedAt': fetchedAt.toUtc().toIso8601String(),
      'isDemo': isDemo,
      'translationFallback': translationFallback,
    };
  }

  factory Horoscope.fromJson(Map<String, dynamic> json) {
    final sign = json['sign'];
    final date = json['date'];
    final language = json['language'];
    final prediction = json['prediction'];
    final theme = json['theme'];
    final rating = json['rating'];
    final luckyColor = json['luckyColor'];
    final luckyNumber = json['luckyNumber'];
    final compatibleSign = json['compatibleSign'];
    final moonPhase = json['moonPhase'];
    final moonPhaseEffect = json['moonPhaseEffect'];
    final fetchedAt = json['fetchedAt'];
    final isDemo = json['isDemo'];
    final translationFallback = json['translationFallback'];

    final parsedSign = sign is String ? _signByName(sign) : null;
    final parsedDate = date is String ? DateOnly.parse(date) : null;
    final parsedFetchedAt = fetchedAt is String
        ? DateTime.tryParse(fetchedAt)
        : null;

    if (parsedSign == null ||
        parsedDate == null ||
        language is! String ||
        prediction is! String ||
        theme is! String ||
        rating is! int ||
        luckyColor is! String ||
        luckyNumber is! int ||
        compatibleSign is! String ||
        moonPhase is! String ||
        moonPhaseEffect is! String ||
        parsedFetchedAt == null ||
        isDemo is! bool ||
        translationFallback is! bool) {
      throw const FormatException('Invalid horoscope');
    }

    return Horoscope(
      sign: parsedSign,
      date: parsedDate,
      language: language,
      prediction: prediction,
      theme: theme,
      rating: rating,
      luckyColor: luckyColor,
      luckyNumber: luckyNumber,
      compatibleSign: compatibleSign,
      moonPhase: moonPhase,
      moonPhaseEffect: moonPhaseEffect,
      fetchedAt: parsedFetchedAt.toUtc(),
      isDemo: isDemo,
      translationFallback: translationFallback,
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
        other.theme == theme &&
        other.rating == rating &&
        other.luckyColor == luckyColor &&
        other.luckyNumber == luckyNumber &&
        other.compatibleSign == compatibleSign &&
        other.moonPhase == moonPhase &&
        other.moonPhaseEffect == moonPhaseEffect &&
        other.fetchedAt == fetchedAt &&
        other.isDemo == isDemo &&
        other.translationFallback == translationFallback;
  }

  @override
  int get hashCode => Object.hash(
    sign,
    date,
    language,
    prediction,
    theme,
    rating,
    luckyColor,
    luckyNumber,
    compatibleSign,
    moonPhase,
    moonPhaseEffect,
    fetchedAt,
    isDemo,
    translationFallback,
  );
}
