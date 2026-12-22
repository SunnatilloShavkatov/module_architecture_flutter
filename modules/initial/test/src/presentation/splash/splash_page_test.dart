import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:initial/src/presentation/splash/splash_page.dart';
import 'package:initial/src/router/initial_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:navigation/navigation.dart';
import 'package:platform_methods/platform_methods.dart';

import '../../../test_helpers/pump_router.dart';

class _FakeInjector extends Fake implements Injector;

class _FakeLocalSource extends Fake implements LocalSource {
  new({required this.hasProfile});

  @override
  final bool hasProfile;
}

class _FakePlatformMethods extends PlatformMethodsPlatform {
  new({required this.emulator});

  final bool emulator;

  @override
  Future<bool> isEmulator() async => emulator;
}

void main() {
  Future<void> pumpSplash(WidgetTester tester, {required bool hasProfile, bool emulator = false}) async {
    PlatformMethodsPlatform.instance = _FakePlatformMethods(emulator: emulator);
    // SplashPage reads LocalSource from the global injector.
    AppInjector.instance.registerSingleton<LocalSource>(_FakeLocalSource(hasProfile: hasProfile));
    addTearDown(() => AppInjector.instance.unregister<LocalSource>());
    await tester.pumpRouter(
      GoRouter(
        routes: [
          ...const InitialRouter().getRouters(_FakeInjector()).where((route) => route.path == Routes.initial),
          for (final path in const [Routes.welcome, Routes.mainHome])
            GoRoute(path: path, name: path, builder: (_, _) => Text(path)),
        ],
      ),
    );
  }

  group('SplashPage', () {
    testWidgets('is replaced by the home page when a user is logged in', (tester) async {
      await pumpSplash(tester, hasProfile: true);

      expect(find.text(Routes.mainHome), findsOneWidget);
      expect(find.byType(SplashPage, skipOffstage: false), findsNothing);
    });

    testWidgets('is replaced by the welcome page when nobody is logged in', (tester) async {
      await pumpSplash(tester, hasProfile: false);

      expect(find.text(Routes.welcome), findsOneWidget);
      expect(find.byType(SplashPage, skipOffstage: false), findsNothing);
    });

    testWidgets('lets an emulator through in non-release builds', (tester) async {
      await pumpSplash(tester, hasProfile: false, emulator: true);

      expect(find.text(Routes.welcome), findsOneWidget);
    });
  });
}
