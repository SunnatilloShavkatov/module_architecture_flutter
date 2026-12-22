import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('num.moneyFormat groups thousands and keeps up to three decimals', () {
    expect(0.moneyFormat, '0');
    expect(999.moneyFormat, '999');
    expect(1000.moneyFormat, '1 000');
    expect(1234567.5.moneyFormat, '1 234 567.5');
    expect((-1234.125).moneyFormat, '-1 234.125');
  });

  test('String.moneyFormat formats numbers and leaves other text alone', () {
    expect('1234567'.moneyFormat, '1 234 567');
    expect('-1000.5'.moneyFormat, '-1 000.5');
    expect('abc'.moneyFormat, 'abc');
    expect(''.moneyFormat, '');
  });
}
