import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:merge_dependencies/merge_dependencies.dart';

void main() {
  group('MergeDependencies.router', () {
    late GoRouter router;

    setUpAll(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      AppInjector.instance
        ..registerSingleton<RouteNavigationObserver>(RouteNavigationObserver())
        ..registerSingleton<GlobalKey<NavigatorState>>(GlobalKey<NavigatorState>());
      router = MergeDependencies.router;
    });

    tearDownAll(() async {
      await AppInjector.instance.unregister<RouteNavigationObserver>();
      await AppInjector.instance.unregister<GlobalKey<NavigatorState>>();
    });

    // Routes.notFound is not listed: it is served by the router's errorBuilder.
    for (final path in const [
      Routes.initial,
      Routes.welcome,
      Routes.mainHome,
      Routes.mainUnits,
      Routes.mainResources,
      Routes.mainMore,
      Routes.noInternet,
      Routes.login,
      Routes.otpLogin,
      Routes.settings,
      Routes.editProfile,
      Routes.chooseThemeModeSheet,
      Routes.notifications,
      Routes.notificationsFilterSheet,
      Routes.clearNotificationsDialog,
      Routes.paymentMethods,
      Routes.addCard,
    ]) {
      test('$path is registered by some module under the same name', () {
        expect(router.configuration.findMatch(Uri.parse(path)).isError, isFalse);
        expect(router.namedLocation(path), path);
      });
    }

    test('an unknown location is an error', () {
      expect(router.configuration.findMatch(Uri.parse('/unknown')).isError, isTrue);
    });
  });
}
