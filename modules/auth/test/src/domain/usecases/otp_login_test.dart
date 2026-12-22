import 'package:auth/src/domain/entities/user_entity.dart';
import 'package:auth/src/domain/repository/auth_repository.dart';
import 'package:auth/src/domain/usecases/otp_login.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

void main() {
  late OtpLogin useCase;
  late _MockAuthRepository mockRepository;

  const tParams = OtpLoginParams(code: '123456');
  const tUser = UserEntity(id: 2, email: 'otp@test.com', firstName: 'Otp', lastName: 'User', role: 'CLIENT');
  const tServerFailure = ServerFailure(message: 'Invalid OTP code');
  const tNoInternetFailure = NoInternetFailure(message: 'No internet');

  setUp(() {
    mockRepository = _MockAuthRepository();
    useCase = OtpLogin(mockRepository);
  });

  // ─── Success ─────────────────────────────────────────────────────────────────
  test('returns UserEntity from repository on success', () async {
    when(() => mockRepository.otpLogin(code: any(named: 'code'))).thenAnswer((_) async => const Right(tUser));

    final result = await useCase(tParams);

    expect(result, const Right<Failure, UserEntity>(tUser));
    verify(() => mockRepository.otpLogin(code: tParams.code)).called(1);
    verifyNoMoreInteractions(mockRepository);
  });

  // ─── Server failure ───────────────────────────────────────────────────────────
  test('returns ServerFailure from repository on server error', () async {
    when(() => mockRepository.otpLogin(code: any(named: 'code'))).thenAnswer((_) async => const Left(tServerFailure));

    final result = await useCase(tParams);

    expect(result, const Left<Failure, UserEntity>(tServerFailure));
    verify(() => mockRepository.otpLogin(code: tParams.code)).called(1);
    verifyNoMoreInteractions(mockRepository);
  });

  // ─── No internet failure ──────────────────────────────────────────────────────
  test('returns NoInternetFailure from repository on network error', () async {
    when(() => mockRepository.otpLogin(code: any(named: 'code')))
        .thenAnswer((_) async => const Left(tNoInternetFailure));

    final result = await useCase(tParams);

    expect(result, isA<Left<Failure, UserEntity>>());
    final failure = (result as Left<Failure, UserEntity>).value;
    expect(failure, isA<NoInternetFailure>());
  });

  // ─── Correct code forwarded ───────────────────────────────────────────────────
  test('calls repository with exact code from params', () async {
    const specificParams = OtpLoginParams(code: '654321');
    when(() => mockRepository.otpLogin(code: any(named: 'code'))).thenAnswer((_) async => const Right(tUser));

    await useCase(specificParams);

    verify(() => mockRepository.otpLogin(code: '654321')).called(1);
  });

  // ─── Calls repository only once ─────────────────────────────────────────────────────
  test('calls repository exactly once', () async {
    when(() => mockRepository.otpLogin(code: any(named: 'code'))).thenAnswer((_) async => const Right(tUser));

    await useCase(tParams);

    verify(() => mockRepository.otpLogin(code: any(named: 'code'))).called(1);
  });
}
