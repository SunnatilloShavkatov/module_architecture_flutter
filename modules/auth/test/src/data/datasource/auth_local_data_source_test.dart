import 'package:auth/src/data/datasource/auth_local_data_source.dart';
import 'package:auth/src/data/models/user_model.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockLocalSource extends Mock implements LocalSource;

void main() {
  late AuthLocalDataSourceImpl dataSource;
  late _MockLocalSource mockLocalSource;

  setUp(() {
    mockLocalSource = _MockLocalSource();
    dataSource = AuthLocalDataSourceImpl(mockLocalSource);
    when(() => mockLocalSource.setAccessToken(any())).thenAnswer((_) async {});
    when(() => mockLocalSource.setFirstName(any())).thenAnswer((_) async {});
    when(() => mockLocalSource.setPhone(any())).thenAnswer((_) async {});
    when(() => mockLocalSource.setUserId(any())).thenAnswer((_) async {});
  });

  group('AuthLocalDataSourceImpl.saveUser', () {
    test('stores the token, name, phone and id', () async {
      const user = UserModel(
        id: 1,
        email: 'user@example.com',
        firstName: 'Test',
        lastName: 'User',
        role: 'CLIENT',
        phone: '+000000000000',
        token: 'test-token',
      );

      await dataSource.saveUser(user);

      verify(() => mockLocalSource.setAccessToken('test-token')).called(1);
      verify(() => mockLocalSource.setFirstName('Test')).called(1);
      verify(() => mockLocalSource.setPhone('+000000000000')).called(1);
      verify(() => mockLocalSource.setUserId(1)).called(1);
      verifyNoMoreInteractions(mockLocalSource);
    });

    test('skips the token and the phone when they are missing', () async {
      const user = UserModel(id: 1, email: 'user@example.com', firstName: 'Test', lastName: 'User', role: 'CLIENT');

      await dataSource.saveUser(user);

      verify(() => mockLocalSource.setFirstName('Test')).called(1);
      verify(() => mockLocalSource.setUserId(1)).called(1);
      verifyNoMoreInteractions(mockLocalSource);
    });

    test('fails when the token cannot be stored', () {
      const user = UserModel(
        id: 1,
        email: 'user@example.com',
        firstName: 'Test',
        lastName: 'User',
        role: 'CLIENT',
        token: 'test-token',
      );
      when(() => mockLocalSource.setAccessToken(any())).thenAnswer((_) async => throw Exception('storage'));

      expect(() => dataSource.saveUser(user), throwsException);
    });
  });
}
