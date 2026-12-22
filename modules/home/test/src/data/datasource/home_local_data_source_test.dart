import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home/src/data/datasource/home_local_data_source.dart';
import 'package:mocktail/mocktail.dart';

class _MockLocalSource extends Mock implements LocalSource;

void main() {
  late _MockLocalSource mockLocalSource;
  late HomeLocalDataSource dataSource;

  setUp(() {
    mockLocalSource = _MockLocalSource();
    dataSource = HomeLocalDataSourceImpl(mockLocalSource);
  });

  group('HomeLocalDataSourceImpl', () {
    test('locale is read from LocalSource', () {
      when(() => mockLocalSource.locale).thenReturn('uz');

      expect(dataSource.locale, 'uz');
    });

    test('locale is null when nothing is stored', () {
      when(() => mockLocalSource.locale).thenReturn(null);

      expect(dataSource.locale, isNull);
    });

    test('firstName is read from LocalSource', () {
      when(() => mockLocalSource.firstName).thenReturn('Test');

      expect(dataSource.firstName, 'Test');
    });
  });
}
