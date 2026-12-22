import 'package:components/src/inputs/upper_case_number_text_formatter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const formatter = UpperCaseNumberTextFormatter();

  TextEditingValue valueOf(String text) => TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: text.length),
  );

  group('UpperCaseNumberTextFormatter', () {
    test('capitalizes every word and keeps the cursor', () {
      expect(formatter.formatEditUpdate(valueOf('test use'), valueOf('test user')), valueOf('Test User'));
    });

    test('rejects digits', () {
      expect(formatter.formatEditUpdate(TextEditingValue.empty, valueOf('1')), TextEditingValue.empty);
      expect(formatter.formatEditUpdate(valueOf('Test'), valueOf('Test1')), valueOf('Test'));
    });

    test('rejects Cyrillic letters', () {
      expect(formatter.formatEditUpdate(valueOf('Test'), valueOf('Testж')), valueOf('Test'));
    });
  });

  group('capitalizeWords', () {
    test('changes only the first letter of each word', () {
      expect(capitalizeWords('hello wORLD'), 'Hello WORLD');
    });

    test('keeps repeated spaces between words', () {
      expect(capitalizeWords('a  b'), 'A  B');
    });

    test('returns an empty string for a blank value', () {
      expect(capitalizeWords(''), isEmpty);
      expect(capitalizeWords('   '), isEmpty);
    });
  });
}
