import 'package:auth/src/data/datasource/auth_local_data_source.dart';
import 'package:auth/src/data/datasource/auth_remote_data_source.dart';
import 'package:auth/src/data/models/user_model.dart';
import 'package:auth/src/data/repository/auth_repository_impl.dart';
import 'package:auth/src/domain/entities/user_entity.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements AuthRemoteDataSource;

class _MockLocal extends Mock implements AuthLocalDataSource;

void main() {
  late AuthRepositoryImpl repository;
  late _MockRemote mockRemote;
  late _MockLocal mockLocal;

  const tUserModel = UserModel(id: 1, email: 't@t.com', firstName: 'T', lastName: 'U', role: 'CLIENT');

  setUp(() {
    mockRemote = _MockRemote();
    mockLocal = _MockLocal();
    repository = AuthRepositoryImpl(mockRemote, mockLocal);
    registerFallbackValue(tUserModel);
  });

  group('AuthRepositoryImpl', () {
    test('login returns Right(UserEntity) on success and saves user', () async {
      when(
        () => mockRemote.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => tUserModel);
      when(() => mockLocal.saveUser(any())).thenAnswer((_) async => {});

      final result = await repository.login(email: 't@t.com', password: 'p');
      expect(result.isRight, true);
      verify(() => mockLocal.saveUser(tUserModel)).called(1);
    });

    test('otpLogin returns Right(UserEntity) on success and saves user', () async {
      when(() => mockRemote.otpLogin(code: any(named: 'code'))).thenAnswer((_) async => tUserModel);
      when(() => mockLocal.saveUser(any())).thenAnswer((_) async => {});

      final result = await repository.otpLogin(code: '123456');
      expect(result.isRight, true);
      verify(() => mockLocal.saveUser(tUserModel)).called(1);
    });

    group('failures', () {
      const tException = ServerException(message: 'Unauthorized', statusCode: 401);
      const tFailure = ServerFailure(message: 'Unauthorized', statusCode: 401);
      final tUnknownFailure = ServerFailure(message: LocalizedMessages.instance.tr(LocalizationKeys.somethingWrong));

      test('login returns the server failure and does not save the user', () async {
        when(
          () => mockRemote.login(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        ).thenThrow(tException);

        final result = await repository.login(email: 't@t.com', password: 'p');

        expect(result, const Left<Failure, UserEntity>(tFailure));
        verifyNever(() => mockLocal.saveUser(any()));
      });

      test('login returns a generic failure when saving the user fails', () async {
        when(
          () => mockRemote.login(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        ).thenAnswer((_) async => tUserModel);
        when(() => mockLocal.saveUser(any())).thenThrow(Exception('storage'));

        final result = await repository.login(email: 't@t.com', password: 'p');

        expect(result, Left<Failure, UserEntity>(tUnknownFailure));
      });

      test('otpLogin returns the server failure and does not save the user', () async {
        when(() => mockRemote.otpLogin(code: any(named: 'code'))).thenThrow(tException);

        final result = await repository.otpLogin(code: '123456');

        expect(result, const Left<Failure, UserEntity>(tFailure));
        verifyNever(() => mockLocal.saveUser(any()));
      });

      test('otpLogin returns a generic failure when saving the user fails', () async {
        when(() => mockRemote.otpLogin(code: any(named: 'code'))).thenAnswer((_) async => tUserModel);
        when(() => mockLocal.saveUser(any())).thenThrow(Exception('storage'));

        final result = await repository.otpLogin(code: '123456');

        expect(result, Left<Failure, UserEntity>(tUnknownFailure));
      });
    });
  });
}
