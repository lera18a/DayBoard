import 'package:day_board/core/utils/stable_hash.dart';

/// Deterministic affirmation index for a local day and zodiac sign.
int affirmationIndex(
  DateTime date,
  String signName,
  int count,
) {
  if (count <= 0) {
    return 0;
  }
  return stableIndex('${date.year}-${date.month}-${date.day}|$signName', count);
}
