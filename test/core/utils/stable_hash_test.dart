import 'package:day_board/core/utils/stable_hash.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('matches the FNV-1a 32-bit reference values', () {
    expect(stableHash(''), 0x811c9dc5);
    expect(stableHash('a'), 0xe40c292c);
    expect(stableHash('foobar'), 0xbf9cf968);
    expect(stableHash('day-board'), 0xac999110);
    expect(stableHash('2026-12-11'), 0xc1211e72);
  });

  test('is stable across calls', () {
    expect(stableHash('taro|2026-12-11'), stableHash('taro|2026-12-11'));
  });

  test('maps into a bounded index', () {
    for (var index = 0; index < 20; index++) {
      final value = stableIndex('seed-$index', 7);
      expect(value, inInclusiveRange(0, 6));
    }
  });

  test('rejects a non-positive length', () {
    expect(() => stableIndex('seed', 0), throwsArgumentError);
  });
}
