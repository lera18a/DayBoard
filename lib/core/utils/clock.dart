/// Source of the current time.
///
/// Injecting a clock keeps date logic testable without changing production
/// behavior.
abstract interface class Clock {
  DateTime now();
}

final class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}
