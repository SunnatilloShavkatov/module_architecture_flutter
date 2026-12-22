import 'package:auth/src/domain/entities/user_entity.dart';
import 'package:auth/src/domain/repository/auth_repository.dart';
import 'package:auth/src/domain/usecases/login.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

void main() {
  late Login useCase;
  late _MockAuthRepository mockRepository;

  const tParams = LoginParams(email: 'admin@test.com', password: 'password');
  const tUser = UserEntity(id: 1, email: 'admin@test.com', firstName: 'Admin', lastName: 'User', role: 'CLIENT');
  const tServerFailure = ServerFailure(message: 'Login failed');
  const tNoInternetFailure = NoInternetFailure(message: 'No internet');
  const tCacheFailure = CacheFailure(message: 'Cache error');

  setUp(() {
    mockRepository = _MockAuthRepository();
    useCase = Login(mockRepository);
  });

  // ─── Success ─────────────────────────────────────────────────────────────────
  test('returns UserEntity from repository on success', () async {
    when(
      () => mockRepository.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => const Right(tUser));

    final result = await useCase(tParams);

    expect(result, const Right<Failure, UserEntity>(tUser));
    verify(() => mockRepository.login(email: tParams.email, password: tParams.password)).called(1);
    verifyNoMoreInteractions(mockRepository);
  });

  // ─── Server failure ───────────────────────────────────────────────────────────
  test('returns ServerFailure from repository on server error', () async {
    when(
      () => mockRepository.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => const Left(tServerFailure));

    final result = await useCase(tParams);

    expect(result, const Left<Failure, UserEntity>(tServerFailure));
    verify(() => mockRepository.login(email: tParams.email, password: tParams.password)).called(1);
    verifyNoMoreInteractions(mockRepository);
  });

  // ─── No internet failure ──────────────────────────────────────────────────────
  test('returns NoInternetFailure from repository on network error', () async {
    when(
      () => mockRepository.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => const Left(tNoInternetFailure));

    final result = await useCase(tParams);

    expect(result, isA<Left<Failure, UserEntity>>());
    final failure = (result as Left<Failure, UserEntity>).value;
    expect(failure, isA<NoInternetFailure>());
  });

  // ─── Cache failure ────────────────────────────────────────────────────────────
  test('returns CacheFailure from repository on cache error', () async {
    when(
      () => mockRepository.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => const Left(tCacheFailure));

    final result = await useCase(tParams);

    expect(result, const Left<Failure, UserEntity>(tCacheFailure));
  });

  // ─── Correct params forwarded ─────────────────────────────────────────────────
  test('calls repository with exact email and password from params', () async {
    const specificParams = LoginParams(email: 'specific@email.com', password: 'supersecret');
    when(
      () => mockRepository.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => const Right(tUser));

    await useCase(specificParams);

    verify(() => mockRepository.login(email: 'specific@email.com', password: 'supersecret')).called(1);
  });

  // ─── Calls repository only once ─────────────────────────────────────────────────────
  test('calls repository exactly once', () async {
    when(
      () => mockRepository.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => const Right(tUser));

    await useCase(tParams);

    verify(
      () => mockRepository.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).called(1);
  });
}
