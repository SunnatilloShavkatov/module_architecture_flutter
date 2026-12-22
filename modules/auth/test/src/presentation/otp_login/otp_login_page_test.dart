import 'package:auth/src/domain/entities/user_entity.dart';
import 'package:auth/src/domain/usecases/otp_login.dart';
import 'package:auth/src/presentation/otp_login/bloc/otp_login_bloc.dart';
import 'package:auth/src/presentation/otp_login/otp_login_page.dart';
import 'package:components/components.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:navigation/navigation.dart';

import '../../../test_helpers/pump_router.dart';

class _MockOtpLogin extends Mock implements OtpLogin;

void main() {
  late _MockOtpLogin mockOtpLogin;

  const tUser = UserEntity(id: 1, email: 'user@example.com', firstName: 'Test', lastName: 'User', role: 'CLIENT');

  setUpAll(() => registerFallbackValue(const OtpLoginParams(code: '')));

  setUp(() => mockOtpLogin = _MockOtpLogin());

  /// Opens the page the way the app does: pushed on top of the login page.
  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpRouter(
      GoRouter(
        initialLocation: Routes.login,
        routes: [
          GoRoute(
            path: Routes.login,
            builder: (context, _) => Scaffold(
              body: TextButton(onPressed: () => context.pushNamed(Routes.otpLogin), child: const Text('login page')),
            ),
          ),
          GoRoute(
            path: Routes.otpLogin,
            name: Routes.otpLogin,
            builder: (_, _) =>
                BlocProvider<OtpLoginBloc>(create: (_) => OtpLoginBloc(mockOtpLogin), child: const OtpLoginPage()),
          ),
          GoRoute(
            path: Routes.mainHome,
            name: Routes.mainHome,
            builder: (_, _) => const Scaffold(body: Text('home page')),
          ),
        ],
      ),
    );
    await tester.tap(find.text('login page'));
    await tester.pumpAndSettle();
  }

  /// The button and the bloc event are throttled for one second.
  Future<void> submit(WidgetTester tester) async {
    final button = find.byType(CustomLoadingButton);
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
  }

  group('OtpLoginPage', () {
    testWidgets('asks for the code and sends nothing when it is blank', (tester) async {
      await pumpPage(tester);

      await tester.enterText(find.byType(TextField), '  ');
      await submit(tester);

      expect(find.text('Verification code required'), findsOneWidget);
      verifyNever(() => mockOtpLogin(any()));
    });

    testWidgets('sends the trimmed code and opens home on success', (tester) async {
      when(() => mockOtpLogin(any())).thenAnswer((_) async => const Right(tUser));
      await pumpPage(tester);

      await tester.enterText(find.byType(TextField), ' 123456 ');
      await submit(tester);

      final params = verify(() => mockOtpLogin(captureAny())).captured.single as OtpLoginParams;
      expect(params.code, '123456');
      expect(find.text('home page'), findsOneWidget);
    });

    testWidgets('stays on the page and shows the message on failure', (tester) async {
      when(() => mockOtpLogin(any())).thenAnswer((_) async => const Left(ServerFailure(message: 'Wrong code')));
      await pumpPage(tester);

      await tester.enterText(find.byType(TextField), '000000');
      await submit(tester);

      expect(find.text('Wrong code'), findsOneWidget);
      expect(find.text('home page'), findsNothing);
    });

    testWidgets('returns to the login page', (tester) async {
      await pumpPage(tester);
      final button = find.text('Sign in via email');
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();

      await tester.tap(button);
      await tester.pumpAndSettle();

      expect(find.byType(OtpLoginPage), findsNothing);
      expect(find.text('login page'), findsOneWidget);
    });
  });
}
