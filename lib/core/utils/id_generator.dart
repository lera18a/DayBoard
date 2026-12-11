import 'package:day_board/core/utils/clock.dart';

/// Generates stable unique identifiers for local entities.
abstract interface class IdGenerator {
  String next();
}

final class TimestampIdGenerator implements IdGenerator {
  TimestampIdGenerator({required this.clock});

  final Clock clock;
  int _counter = 0;

  @override
  String next() {
    final micros = clock.now().microsecondsSinceEpoch;
    final id = '$micros-${_counter++}';
    return id;
  }
}
