import 'package:auth/src/domain/entities/user_entity.dart';
import 'package:auth/src/domain/usecases/login.dart';
import 'package:auth/src/presentation/login/bloc/login_bloc.dart';
import 'package:auth/src/presentation/login/login_page.dart';
import 'package:components/components.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:navigation/navigation.dart';

import '../../../test_helpers/pump_router.dart';

class _MockLogin extends Mock implements Login;

void main() {
  late _MockLogin mockLogin;

  const tUser = UserEntity(id: 1, email: 'user@example.com', firstName: 'Test', lastName: 'User', role: 'CLIENT');

  setUpAll(() => registerFallbackValue(const LoginParams(email: '', password: '')));

  setUp(() => mockLogin = _MockLogin());

  Future<void> pumpPage(WidgetTester tester) => tester.pumpRouter(
    GoRouter(
      initialLocation: Routes.login,
      routes: [
        GoRoute(
          path: Routes.login,
          builder: (_, _) => BlocProvider<LoginBloc>(create: (_) => LoginBloc(mockLogin), child: const LoginPage()),
        ),
        GoRoute(
          path: Routes.otpLogin,
          name: Routes.otpLogin,
          builder: (_, _) => const Scaffold(body: Text('otp page')),
        ),
        GoRoute(
          path: Routes.mainHome,
          name: Routes.mainHome,
          builder: (_, _) => const Scaffold(body: Text('home page')),
        ),
      ],
    ),
  );

  Future<void> enterCredentials(WidgetTester tester, {required String email, required String password}) async {
    await tester.enterText(find.byType(TextFormField).first, email);
    await tester.enterText(find.byType(TextFormField).last, password);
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

  bool isPasswordObscured(WidgetTester tester) =>
      tester.widget<EditableText>(find.byType(EditableText).last).obscureText;

  group('LoginPage', () {
    testWidgets('shows validation errors and sends nothing when the form is empty', (tester) async {
      await pumpPage(tester);

      await submit(tester);

      expect(find.text('Email required'), findsOneWidget);
      expect(find.text('Password required'), findsOneWidget);
      verifyNever(() => mockLogin(any()));
    });

    testWidgets('sends the trimmed credentials and opens home on success', (tester) async {
      when(() => mockLogin(any())).thenAnswer((_) async => const Right(tUser));
      await pumpPage(tester);

      await enterCredentials(tester, email: ' user@example.com ', password: 'test-password');
      await submit(tester);

      final params = verify(() => mockLogin(captureAny())).captured.single as LoginParams;
      expect(params.email, 'user@example.com');
      expect(params.password, 'test-password');
      expect(find.text('home page'), findsOneWidget);
    });

    testWidgets('stays on the page and shows the message on failure', (tester) async {
      when(() => mockLogin(any())).thenAnswer((_) async => const Left(ServerFailure(message: 'Wrong credentials')));
      await pumpPage(tester);

      await enterCredentials(tester, email: 'user@example.com', password: 'test-password');
      await submit(tester);

      expect(find.text('Wrong credentials'), findsOneWidget);
      expect(find.text('home page'), findsNothing);
    });

    testWidgets('hides the password until the eye icon is tapped', (tester) async {
      await pumpPage(tester);
      expect(isPasswordObscured(tester), isTrue);

      await tester.tap(find.byIcon(Icons.visibility_off_outlined));
      await tester.pump();

      expect(isPasswordObscured(tester), isFalse);
      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    });

    testWidgets('toggles the remember me checkbox', (tester) async {
      await pumpPage(tester);
      await tester.ensureVisible(find.byType(Checkbox));

      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();

      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    });

    testWidgets('opens the OTP page', (tester) async {
      await pumpPage(tester);
      final button = find.text('Sign in via Telegram');
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();

      await tester.tap(button);
      await tester.pumpAndSettle();

      expect(find.text('otp page'), findsOneWidget);
    });
  });
}
