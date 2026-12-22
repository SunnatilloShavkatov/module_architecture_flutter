import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('counts and indexes of a list with separators', () {
    // 3 items + 2 separators.
    expect(3.doubleTheListCount, 5);
    expect(3.lastIndex, 4);
    expect([for (int i = 0; i < 5; i++) i.exactIndex], [0, 0, 1, 1, 2]);
    expect(0.doubleTheListCount, 0);
  });

  test('toRound returns the number of rows', () {
    expect(9.toRound(3), 3);
    expect(10.toRound(3), 4);
    expect(0.toRound(3), 0);
  });
}
