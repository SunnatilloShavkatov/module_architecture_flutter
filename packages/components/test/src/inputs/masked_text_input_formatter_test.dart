import 'package:components/src/inputs/masked_text_input_formatter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final formatter = MaskedTextInputFormatter(mask: 'XX.XX.XXXX', separator: '.', filter: RegExp('[0-9]'));

  TextEditingValue valueOf(String text) => TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: text.length),
  );

  group('MaskedTextInputFormatter', () {
    test('keeps a digit that is not next to a separator', () {
      expect(formatter.formatEditUpdate(valueOf('1'), valueOf('12')), valueOf('12'));
    });

    test('inserts the separator before the digit that follows it in the mask', () {
      expect(formatter.formatEditUpdate(valueOf('12'), valueOf('123')), valueOf('12.3'));
      expect(formatter.formatEditUpdate(valueOf('12.34'), valueOf('12.345')), valueOf('12.34.5'));
    });

    test('formats a full unformatted value pasted into an empty field', () {
      expect(formatter.formatEditUpdate(TextEditingValue.empty, valueOf('31122024')), valueOf('31.12.2024'));
    });

    test('rejects characters that do not match the filter', () {
      expect(formatter.formatEditUpdate(valueOf('12'), valueOf('12a')), valueOf('12'));
    });

    test('rejects text longer than the mask', () {
      expect(formatter.formatEditUpdate(valueOf('31.12.2024'), valueOf('31.12.20245')), valueOf('31.12.2024'));
    });

    test('removes the trailing separator when deleting', () {
      expect(formatter.formatEditUpdate(valueOf('12.3'), valueOf('12.')), valueOf('12'));
    });

    test('allows clearing the field', () {
      expect(formatter.formatEditUpdate(valueOf('1'), valueOf('')), valueOf(''));
    });
  });
}
