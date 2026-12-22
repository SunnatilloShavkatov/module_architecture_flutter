import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('DateTime is formatted for display and for the API', () {
    final date = DateTime(2026, 2, 3, 4, 5, 6);

    expect(date.formatDate, '03.02.2026');
    expect(date.formatDateTime, '2026-02-03T04:05:06Z');
  });

  test('timeZone adds the offset without milliseconds', () {
    expect(DateTime.utc(2026, 2, 3, 4, 5, 6, 7).timeZone(), '2026-02-03T04:05:06+00:00');
  });

  test('parsing an empty string gives an empty string', () {
    expect(''.date(), '');
    expect(''.dateTime(), '');
    expect(''.dateTime1(), '');
    expect(''.dateTime2(), '');
    expect(''.time(), '');
    expect(''.time1(), '');
  });

  test('htmlToText strips tags and keeps plain text', () {
    expect('<b>Bold</b>'.htmlToText.trim(), 'Bold');
    expect('plain'.htmlToText, 'plain');
  });
}
