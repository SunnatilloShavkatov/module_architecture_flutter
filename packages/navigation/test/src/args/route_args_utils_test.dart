import 'package:flutter_test/flutter_test.dart';
import 'package:navigation/navigation.dart';

void main() {
  group('normalizeExtraMap', () {
    test('returns a typed map as is', () {
      final extra = <String, dynamic>{'id': 1};

      expect(normalizeExtraMap(extra), same(extra));
    });

    test('converts an untyped map and drops non-string keys', () {
      expect(normalizeExtraMap(<Object?, Object?>{'id': 1, 2: 'dropped'}), {'id': 1});
    });

    test('returns null when nothing usable is left', () {
      expect(normalizeExtraMap(null), isNull);
      expect(normalizeExtraMap('text'), isNull);
      expect(normalizeExtraMap(<Object?, Object?>{}), isNull);
      expect(normalizeExtraMap(<Object?, Object?>{1: 'dropped'}), isNull);
    });
  });

  test('normalizeMap converts nested maps and lists', () {
    final result = normalizeMap(<Object?, Object?>{
      'user': <Object?, Object?>{'name': 'Test', 1: 'dropped'},
      'items': <Object?>[
        <Object?, Object?>{'id': 1},
        'plain',
        null,
      ],
    });

    expect(result, {
      'user': {'name': 'Test'},
      'items': [
        {'id': 1},
        'plain',
        null,
      ],
    });
    expect(result['user'], isA<Map<String, dynamic>>());
    expect((result['items'] as List).first, isA<Map<String, dynamic>>());
  });

  test('toNullableInt reads numbers and numeric strings', () {
    expect(toNullableInt(7), 7);
    expect(toNullableInt(7.9), 7);
    expect(toNullableInt('7'), 7);
    expect(toNullableInt('seven'), isNull);
    expect(toNullableInt(true), isNull);
    expect(toNullableInt(null), isNull);
  });

  test('toBool reads booleans and strings and falls back for the rest', () {
    expect(toBool(true), isTrue);
    expect(toBool(false, fallback: true), isFalse);
    expect(toBool('TRUE'), isTrue);
    expect(toBool('no', fallback: true), isFalse);
    expect(toBool(null), isFalse);
    expect(toBool(1, fallback: true), isTrue);
  });

  test('toIntList reads lists and comma separated strings and skips invalid items', () {
    expect(toIntList([1, '2', 3.0, 'x', null]), [1, 2, 3]);
    expect(toIntList('1,2,x,3'), [1, 2, 3]);
    expect(toIntList(''), isEmpty);
    expect(toIntList(null), isEmpty);
  });

  test('compactQueryParameters drops null values and keeps empty ones', () {
    expect(compactQueryParameters({'a': '1', 'b': null, 'c': ''}), {'a': '1', 'c': ''});
  });
}
