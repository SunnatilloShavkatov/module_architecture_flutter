import 'package:components/src/inputs/money_text_input_formatter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const formatter = MoneyTextInputFormatter();

  TextEditingValue valueOf(String text, {int? cursor}) => TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: cursor ?? text.length),
  );

  group('MoneyTextInputFormatter', () {
    test('leaves amounts up to three digits ungrouped', () {
      expect(formatter.formatEditUpdate(valueOf('10'), valueOf('100')), valueOf('100'));
    });

    test('groups digits by three from the right', () {
      expect(formatter.formatEditUpdate(valueOf('100'), valueOf('1000')), valueOf('1 000'));
      expect(formatter.formatEditUpdate(TextEditingValue.empty, valueOf('1234567')), valueOf('1 234 567'));
    });

    test('regroups after a digit was deleted', () {
      expect(formatter.formatEditUpdate(valueOf('1 000'), valueOf('1 00')), valueOf('100'));
    });

    test('keeps the cursor next to a digit typed in the middle', () {
      final result = formatter.formatEditUpdate(valueOf('1 234', cursor: 1), valueOf('19 234', cursor: 2));

      expect(result, valueOf('19 234', cursor: 2));
    });

    test('adds the dollar sign to a USD amount entered at once', () {
      const usdFormatter = MoneyTextInputFormatter(isUsd: true);

      expect(usdFormatter.formatEditUpdate(TextEditingValue.empty, valueOf('1000')), valueOf(r'$1 000'));
    });

    test('allows clearing the field', () {
      expect(formatter.formatEditUpdate(valueOf('1'), valueOf('')).text, isEmpty);
    });

    test('returns the new value when only the cursor moved', () {
      final moved = valueOf('1 000', cursor: 1);

      expect(formatter.formatEditUpdate(valueOf('1 000'), moved), moved);
    });
  });
}
