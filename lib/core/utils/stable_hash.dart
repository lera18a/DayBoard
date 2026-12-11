/// FNV-1a 32-bit hash over UTF-16 code units.
///
/// Used where a value must be stable across reloads and platforms, for example
/// choosing the daily affirmation.
int stableHash(String value) {
  var hash = 0x811c9dc5;
  for (final codeUnit in value.codeUnits) {
    hash ^= codeUnit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}

/// Maps [seed] into `0..length-1` deterministically.
int stableIndex(String seed, int length) {
  if (length <= 0) {
    throw ArgumentError.value(length, 'length', 'Must be positive');
  }
  return stableHash(seed) % length;
}
