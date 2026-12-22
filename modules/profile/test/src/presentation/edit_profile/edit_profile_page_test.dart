import 'dart:async';

import 'package:components/components.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:navigation/navigation.dart';
import 'package:profile/src/domain/entities/profile_user_entity.dart';
import 'package:profile/src/domain/usecases/get_profile_user.dart';
import 'package:profile/src/domain/usecases/update_profile_user.dart';
import 'package:profile/src/presentation/edit_profile/args/edit_profile_args.dart';
import 'package:profile/src/presentation/edit_profile/edit_profile_page.dart';
import 'package:profile/src/presentation/profile/bloc/profile_bloc.dart';
import 'package:profile/src/router/profile_router.dart';

import '../../../test_helpers/pump_router.dart';

class _MockGetProfileUser extends Mock implements GetProfileUser;

class _MockUpdateProfileUser extends Mock implements UpdateProfileUser;

class _MockInjector extends Mock implements Injector;

void main() {
  late _MockUpdateProfileUser mockUpdateProfileUser;
  late _MockInjector mockInjector;
  late GoRouter router;
  Object? popResult;

  const tUser = ProfileUserEntity(
    id: 1,
    email: 'user@test.com',
    firstName: 'John',
    lastName: 'Doe',
    role: 'CLIENT',
    phone: '+998900000000',
    username: 'johndoe',
    specialization: 'Barber',
  );

  setUpAll(
    () => registerFallbackValue(
      const UpdateProfileUserParams(username: '', firstName: '', lastName: '', phone: '', specialization: ''),
    ),
  );

  setUp(() {
    popResult = null;
    mockUpdateProfileUser = _MockUpdateProfileUser();
    mockInjector = _MockInjector();
    when(() => mockInjector.getAsync<PackageInfo>()).thenAnswer(
      (_) async => PackageInfo(appName: 'TestApp', packageName: 'com.test.app', version: '1.0.0', buildNumber: '1'),
    );
    when(() => mockInjector.get<ProfileBloc>())
        .thenAnswer((_) => ProfileBloc(_MockGetProfileUser(), mockUpdateProfileUser, mockInjector));
    router = GoRouter(
      routes: [
        GoRoute(path: Routes.initial, builder: (_, _) => const Scaffold()),
        ...const ProfileRouter().getRouters(mockInjector),
      ],
    );
  });

  /// Opens the page the way the app does; the value it pops with ends up in [popResult].
  Future<void> openPage(WidgetTester tester) async {
    await tester.pumpRouter(router);
    unawaited(
      router
          .pushNamed<Object?>(Routes.editProfile, extra: const EditProfileArgs(user: tUser))
          .then((value) => popResult = value),
    );
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  String? textOf(WidgetTester tester, String label) => tester.widget<TextFormField>(field(label)).controller?.text;

  Future<void> save(WidgetTester tester) async {
    await tester.ensureVisible(find.byType(CustomLoadingButton));
    await tester.tap(find.byType(CustomLoadingButton));
    await tester.pumpAndSettle();
    // Let the 1 second throttle window of the button and the bloc finish.
    await tester.pump(const Duration(seconds: 1));
  }

  group('EditProfilePage', () {
    testWidgets('prefills the fields from the args', (tester) async {
      await openPage(tester);

      expect(textOf(tester, 'Username'), 'johndoe');
      expect(textOf(tester, 'Mobile Number'), '+998900000000');
      expect(textOf(tester, 'First Name'), 'John');
      expect(textOf(tester, 'Last Name'), 'Doe');
      expect(textOf(tester, 'Occupation'), 'Barber');
    });

    testWidgets('prefills the fields from query parameters on a deep link', (tester) async {
      await tester.pumpRouter(router);

      router.go('${Routes.editProfile}?firstName=John&username=johndoe');
      await tester.pumpAndSettle();

      expect(textOf(tester, 'First Name'), 'John');
      expect(textOf(tester, 'Username'), 'johndoe');
      expect(textOf(tester, 'Last Name'), isEmpty);
    });

    testWidgets('sends the trimmed values and pops with true', (tester) async {
      when(() => mockUpdateProfileUser(any())).thenAnswer((_) async => const Right(tUser));
      await openPage(tester);

      await tester.enterText(field('First Name'), ' Johnny ');
      await save(tester);

      final params = verify(() => mockUpdateProfileUser(captureAny())).captured.single as UpdateProfileUserParams;
      expect(params.firstName, 'Johnny');
      expect(params.lastName, 'Doe');
      expect(params.username, 'johndoe');
      expect(params.phone, '+998900000000');
      expect(params.specialization, 'Barber');
      expect(popResult, isTrue);
      expect(find.byType(EditProfilePage), findsNothing);
      expect(find.text('Profile updated successfully'), findsOneWidget);
    });

    testWidgets('shows a validation error and sends nothing when a field is blank', (tester) async {
      await openPage(tester);

      await tester.enterText(field('Last Name'), '  ');
      await save(tester);

      expect(find.text('Required'), findsOneWidget);
      verifyNever(() => mockUpdateProfileUser(any()));
    });

    testWidgets('stays open and shows the error when the update fails', (tester) async {
      when(() => mockUpdateProfileUser(any()))
          .thenAnswer((_) async => const Left(ServerFailure(message: 'Phone is taken')));
      await openPage(tester);

      await save(tester);

      expect(find.text('Phone is taken'), findsOneWidget);
      expect(find.byType(EditProfilePage), findsOneWidget);
      expect(popResult, isNull);
    });
  });
}
