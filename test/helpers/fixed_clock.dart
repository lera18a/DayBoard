import 'package:day_board/core/utils/clock.dart';

final class FixedClock implements Clock {
  FixedClock(this._now);

  final DateTime _now;

  @override
  DateTime now() => _now;
}
