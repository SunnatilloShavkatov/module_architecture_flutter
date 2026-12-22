import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:navigation/navigation.dart';
import 'package:profile/src/domain/entities/profile_user_entity.dart';
import 'package:profile/src/domain/usecases/get_profile_user.dart';
import 'package:profile/src/domain/usecases/update_profile_user.dart';
import 'package:profile/src/presentation/edit_profile/args/edit_profile_args.dart';
import 'package:profile/src/presentation/profile/bloc/profile_bloc.dart';
import 'package:profile/src/profile_page_factory.dart';

import '../../../test_helpers/pump_router.dart';

class _MockGetProfileUser extends Mock implements GetProfileUser;

class _MockUpdateProfileUser extends Mock implements UpdateProfileUser;

class _MockInjector extends Mock implements Injector;

void main() {
  late _MockGetProfileUser mockGetProfileUser;
  late _MockInjector mockInjector;

  const tUser = ProfileUserEntity(
    id: 1,
    email: 'user@test.com',
    firstName: 'John',
    lastName: 'Doe',
    role: 'CLIENT',
    phone: '+998900000000',
  );

  setUp(() {
    mockGetProfileUser = _MockGetProfileUser();
    mockInjector = _MockInjector();
    when(() => mockInjector.getAsync<PackageInfo>()).thenAnswer(
      (_) async => PackageInfo(appName: 'TestApp', packageName: 'com.test.app', version: '2.5.1', buildNumber: '1'),
    );
    when(() => mockInjector.get<ProfileBloc>())
        .thenAnswer((_) => ProfileBloc(mockGetProfileUser, _MockUpdateProfileUser(), mockInjector));
  });

  /// Pumps the page created by the factory; other screens are stubs that show their path and pop with [popResult].
  Future<GoRouter> pumpPage(WidgetTester tester, {bool? popResult}) async {
    final router = GoRouter(
      initialLocation: Routes.mainMore,
      routes: [
        GoRoute(path: Routes.mainMore, builder: (_, _) => const ProfilePageFactory().create(mockInjector)),
        for (final path in const [Routes.editProfile, Routes.settings, Routes.notifications, Routes.paymentMethods])
          GoRoute(
            path: path,
            name: path,
            builder: (context, _) => TextButton(onPressed: () => context.pop(popResult), child: Text(path)),
          ),
      ],
    );
    await tester.pumpRouter(router);
    return router;
  }

  Future<void> openAndCloseEditProfile(WidgetTester tester) async {
    await tester.tap(find.text('Edit Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(Routes.editProfile));
    await tester.pumpAndSettle();
    // Let the 1 second throttle window of the button finish.
    await tester.pump(const Duration(seconds: 1));
  }

  group('ProfilePage', () {
    testWidgets('shows the name, initials and formatted phone of the user', (tester) async {
      when(() => mockGetProfileUser()).thenAnswer((_) async => const Right(tUser));

      await pumpPage(tester);

      expect(find.text('John Doe'), findsOneWidget);
      expect(find.text('JD'), findsOneWidget);
      expect(find.text('+998 90 000 00 00'), findsOneWidget);
    });

    testWidgets('shows the app version', (tester) async {
      when(() => mockGetProfileUser()).thenAnswer((_) async => const Right(tUser));

      await pumpPage(tester);

      expect(find.text('2.5.1'), findsOneWidget);
    });

    testWidgets('shows a fallback name and no phone when the user has neither', (tester) async {
      when(() => mockGetProfileUser()).thenAnswer(
        (_) async => const Right(ProfileUserEntity(id: 1, email: '', firstName: '', lastName: '', role: 'CLIENT')),
      );

      await pumpPage(tester);

      expect(find.text('User'), findsOneWidget);
      expect(find.text('U'), findsOneWidget);
      expect(find.textContaining('+998'), findsNothing);
    });

    testWidgets('shows the error and loads the user again on retry', (tester) async {
      final responses = [
        const Left<Failure, ProfileUserEntity>(ServerFailure(message: 'Unavailable')),
        const Right<Failure, ProfileUserEntity>(tUser),
      ];
      when(() => mockGetProfileUser()).thenAnswer((_) async => responses.removeAt(0));
      await pumpPage(tester);
      expect(find.text('Unavailable'), findsOneWidget);

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Unavailable'), findsNothing);
      expect(find.text('John Doe'), findsOneWidget);
    });

    testWidgets('opens the edit page with the current user as args', (tester) async {
      when(() => mockGetProfileUser()).thenAnswer((_) async => const Right(tUser));
      final router = await pumpPage(tester);

      await tester.tap(find.text('Edit Profile'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text(Routes.editProfile), findsOneWidget);
      expect(router.state.extra, const EditProfileArgs(user: tUser));
    });

    testWidgets('loads the user again after a successful edit', (tester) async {
      when(() => mockGetProfileUser()).thenAnswer((_) async => const Right(tUser));
      await pumpPage(tester, popResult: true);

      await openAndCloseEditProfile(tester);

      verify(() => mockGetProfileUser()).called(2);
    });

    testWidgets('does not load the user again when the edit is cancelled', (tester) async {
      when(() => mockGetProfileUser()).thenAnswer((_) async => const Right(tUser));
      await pumpPage(tester);

      await openAndCloseEditProfile(tester);

      verify(() => mockGetProfileUser()).called(1);
    });

    for (final (title, path) in const [
      ('Settings', Routes.settings),
      ('Notifications', Routes.notifications),
      ('Payment Methods', Routes.paymentMethods),
    ]) {
      testWidgets('menu item "$title" opens $path', (tester) async {
        when(() => mockGetProfileUser()).thenAnswer((_) async => const Right(tUser));
        await pumpPage(tester);

        await tester.ensureVisible(find.text(title));
        await tester.pumpAndSettle();
        await tester.tap(find.text(title));
        await tester.pumpAndSettle();

        expect(find.text(path), findsOneWidget);
      });
    }
  });
}
