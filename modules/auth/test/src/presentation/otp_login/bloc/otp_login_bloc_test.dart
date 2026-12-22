import 'package:auth/src/domain/entities/user_entity.dart';
import 'package:auth/src/domain/repository/auth_repository.dart';
import 'package:auth/src/domain/usecases/otp_login.dart';
import 'package:auth/src/presentation/otp_login/bloc/otp_login_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// OtpLogin is final class — mock the AuthRepository and use a real OtpLogin
class _MockAuthRepository extends Mock implements AuthRepository;

void main() {
  late OtpLoginBloc otpLoginBloc;
  late OtpLogin otpLogin;
  late _MockAuthRepository mockAuthRepository;

  const tUser = UserEntity(id: 2, email: 'otp@test.com', firstName: 'Otp', lastName: 'User', role: 'CLIENT');
  const tServerFailure = ServerFailure(message: 'Invalid OTP code');
  const tNoInternetFailure = NoInternetFailure(message: 'No internet connection');

  setUp(() {
    mockAuthRepository = _MockAuthRepository();
    otpLogin = OtpLogin(mockAuthRepository);
    otpLoginBloc = OtpLoginBloc(otpLogin);
  });

  tearDown(() => otpLoginBloc.close());

  // ─── Initial state ────────────────────────────────────────────────────────────
  test('initial state is OtpLoginInitialState', () {
    expect(otpLoginBloc.state, const OtpLoginInitialState());
  });

  // ─── Success ─────────────────────────────────────────────────────────────────
  blocTest<OtpLoginBloc, OtpLoginState>(
    'emits [OtpLoginLoadingState, OtpLoginSuccessState] on successful OTP login',
    build: () {
      when(() => mockAuthRepository.otpLogin(code: any(named: 'code'))).thenAnswer((_) async => const Right(tUser));
      return otpLoginBloc;
    },
    act: (bloc) => bloc.add(const SubmitOtpLoginEvent(code: '123456')),
    expect: () => [const OtpLoginLoadingState(), const OtpLoginSuccessState(user: tUser)],
    verify: (_) => verify(() => mockAuthRepository.otpLogin(code: '123456')).called(1),
  );

  // ─── Server failure ───────────────────────────────────────────────────────────
  blocTest<OtpLoginBloc, OtpLoginState>(
    'emits [OtpLoginLoadingState, OtpLoginFailureState] on server failure',
    build: () {
      when(() => mockAuthRepository.otpLogin(code: any(named: 'code')))
          .thenAnswer((_) async => const Left(tServerFailure));
      return otpLoginBloc;
    },
    act: (bloc) => bloc.add(const SubmitOtpLoginEvent(code: '000000')),
    expect: () => [const OtpLoginLoadingState(), const OtpLoginFailureState(message: 'Invalid OTP code')],
    verify: (_) => verify(() => mockAuthRepository.otpLogin(code: any(named: 'code'))).called(1),
  );

  // ─── No internet failure ──────────────────────────────────────────────────────
  blocTest<OtpLoginBloc, OtpLoginState>(
    'emits [OtpLoginLoadingState, OtpLoginFailureState] on no internet failure',
    build: () {
      when(() => mockAuthRepository.otpLogin(code: any(named: 'code')))
          .thenAnswer((_) async => const Left(tNoInternetFailure));
      return otpLoginBloc;
    },
    act: (bloc) => bloc.add(const SubmitOtpLoginEvent(code: '123456')),
    expect: () => [const OtpLoginLoadingState(), const OtpLoginFailureState(message: 'No internet connection')],
  );

  // ─── Duplicate event while loading ───────────────────────────────────────────
  blocTest<OtpLoginBloc, OtpLoginState>(
    'does not process second submit while already loading',
    build: () {
      when(() => mockAuthRepository.otpLogin(code: any(named: 'code'))).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        return const Right(tUser);
      });
      return otpLoginBloc;
    },
    act: (bloc) {
      bloc
        ..add(const SubmitOtpLoginEvent(code: '123456'))
        ..add(const SubmitOtpLoginEvent(code: '123456'));
    },
    wait: const Duration(milliseconds: 300),
    expect: () => [const OtpLoginLoadingState(), const OtpLoginSuccessState(user: tUser)],
    verify: (_) => verify(() => mockAuthRepository.otpLogin(code: any(named: 'code'))).called(1),
  );

  // ─── Can submit again after failure ──────────────────────────────────────────
  blocTest<OtpLoginBloc, OtpLoginState>(
    'can submit again after a previous failure',
    build: () {
      when(() => mockAuthRepository.otpLogin(code: any(named: 'code'))).thenAnswer((_) async => const Right(tUser));
      return otpLoginBloc;
    },
    seed: () => const OtpLoginFailureState(message: 'Previous error'),
    act: (bloc) => bloc.add(const SubmitOtpLoginEvent(code: '654321')),
    expect: () => [const OtpLoginLoadingState(), const OtpLoginSuccessState(user: tUser)],
  );

  // ─── OtpLoginSuccessState carries correct user ─────────────────────────────────────
  blocTest<OtpLoginBloc, OtpLoginState>(
    'OtpLoginSuccessState contains the user returned from usecase',
    build: () {
      const specificUser = UserEntity(
        id: 42,
        email: 'specific@test.com',
        firstName: 'Specific',
        lastName: 'User',
        role: 'STAFF',
      );
      when(() => mockAuthRepository.otpLogin(code: any(named: 'code')))
          .thenAnswer((_) async => const Right(specificUser));
      return otpLoginBloc;
    },
    act: (bloc) => bloc.add(const SubmitOtpLoginEvent(code: '999999')),
    expect: () => [
      const OtpLoginLoadingState(),
      const OtpLoginSuccessState(
        user: UserEntity(id: 42, email: 'specific@test.com', firstName: 'Specific', lastName: 'User', role: 'STAFF'),
      ),
    ],
  );

  // ─── Correct code forwarded to repository ──────────────────────────────────────────
  blocTest<OtpLoginBloc, OtpLoginState>(
    'passes exact OTP code to AuthRepository',
    build: () {
      when(() => mockAuthRepository.otpLogin(code: any(named: 'code'))).thenAnswer((_) async => const Right(tUser));
      return otpLoginBloc;
    },
    act: (bloc) => bloc.add(const SubmitOtpLoginEvent(code: '789012')),
    verify: (_) => verify(() => mockAuthRepository.otpLogin(code: '789012')).called(1),
  );
}
