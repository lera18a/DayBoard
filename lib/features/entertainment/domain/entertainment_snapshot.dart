import 'package:day_board/core/domain/date_only.dart';
import 'package:flutter/foundation.dart';

@immutable
final class TarotDraw {
  const TarotDraw({
    required this.date,
    required this.cardId,
    required this.drawnAt,
  });

  final DateOnly date;
  final String cardId;
  final DateTime drawnAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'date': date.iso,
      'cardId': cardId,
      'drawnAt': drawnAt.toUtc().toIso8601String(),
    };
  }

  factory TarotDraw.fromJson(Map<String, dynamic> json) {
    final date = json['date'];
    final cardId = json['cardId'];
    final drawnAt = json['drawnAt'];
    final parsedDate = date is String ? DateTime.tryParse(date) : null;
    final parsedAt = drawnAt is String ? DateTime.tryParse(drawnAt) : null;
    if (parsedDate == null || cardId is! String || parsedAt == null) {
      throw const FormatException('Invalid tarot draw');
    }
    return TarotDraw(
      date: DateOnly.parse(date as String),
      cardId: cardId,
      drawnAt: parsedAt.toUtc(),
    );
  }
}

@immutable
final class DiceRoll {
  const DiceRoll({
    required this.date,
    required this.value,
    required this.rolledAt,
  });

  final DateOnly date;
  final int value;
  final DateTime rolledAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'date': date.iso,
      'value': value,
      'rolledAt': rolledAt.toUtc().toIso8601String(),
    };
  }

  factory DiceRoll.fromJson(Map<String, dynamic> json) {
    final date = json['date'];
    final value = json['value'];
    final rolledAt = json['rolledAt'];
    final parsedDate = date is String ? DateTime.tryParse(date) : null;
    final parsedAt = rolledAt is String ? DateTime.tryParse(rolledAt) : null;
    if (parsedDate == null ||
        value is! int ||
        value < 1 ||
        value > 6 ||
        parsedAt == null) {
      throw const FormatException('Invalid dice roll');
    }
    return DiceRoll(
      date: DateOnly.parse(date as String),
      value: value,
      rolledAt: parsedAt.toUtc(),
    );
  }
}

@immutable
final class EntertainmentSnapshot {
  const EntertainmentSnapshot({this.tarot, this.dice});

  final TarotDraw? tarot;
  final DiceRoll? dice;

  EntertainmentSnapshot copyWith({
    TarotDraw? tarot,
    DiceRoll? dice,
    bool clearTarot = false,
    bool clearDice = false,
  }) {
    return EntertainmentSnapshot(
      tarot: clearTarot ? null : (tarot ?? this.tarot),
      dice: clearDice ? null : (dice ?? this.dice),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'tarot': tarot?.toJson(),
      'dice': dice?.toJson(),
    };
  }

  factory EntertainmentSnapshot.fromJson(Map<String, dynamic> json) {
    TarotDraw? tarot;
    DiceRoll? dice;
    final rawTarot = json['tarot'];
    final rawDice = json['dice'];
    if (rawTarot is Map) {
      try {
        tarot = TarotDraw.fromJson(Map<String, dynamic>.from(rawTarot));
      } on FormatException {
        tarot = null;
      }
    }
    if (rawDice is Map) {
      try {
        dice = DiceRoll.fromJson(Map<String, dynamic>.from(rawDice));
      } on FormatException {
        dice = null;
      }
    }
    return EntertainmentSnapshot(tarot: tarot, dice: dice);
  }
}
