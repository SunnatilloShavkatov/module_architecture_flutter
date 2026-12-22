import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:merge_dependencies/merge_dependencies.dart';
import 'package:merge_dependencies/src/services/app_navigation_service_impl.dart';

void main() {
  late RouteNavigationObserver observer;
  late GlobalKey<NavigatorState> navigatorKey;
  late AppNavigationServiceImpl service;

  setUp(() {
    observer = RouteNavigationObserver();
    navigatorKey = GlobalKey<NavigatorState>();
    service = AppNavigationServiceImpl(navigatorKey, observer);
  });

  Future<void> pumpApp(WidgetTester tester) async {
    final router = GoRouter(
      navigatorKey: navigatorKey,
      observers: [observer],
      initialLocation: Routes.mainHome,
      routes: [
        for (final path in const [Routes.initial, Routes.mainHome, Routes.noInternet])
          CupertinoRoute(path: path, name: path, builder: (_, _) => Text(path)),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
  }

  group('AppNavigationServiceImpl', () {
    testWidgets('isCurrentPath tells which pages are open', (tester) async {
      await pumpApp(tester);

      expect(service.isCurrentPath(Routes.mainHome), isTrue);
      expect(service.isCurrentPath(Routes.noInternet), isFalse);
    });

    testWidgets('navigateToNoInternet opens the page only once', (tester) async {
      await pumpApp(tester);

      unawaited(service.navigateToNoInternet());
      await tester.pumpAndSettle();
      await service.navigateToNoInternet();
      await tester.pumpAndSettle();

      expect(find.text(Routes.noInternet), findsOneWidget);
      expect(observer.currentRoutes, [Routes.mainHome, Routes.noInternet]);
    });

    testWidgets('navigateToInitial drops the open pages', (tester) async {
      await pumpApp(tester);
      unawaited(service.navigateToNoInternet());
      await tester.pumpAndSettle();

      service.navigateToInitial();
      await tester.pumpAndSettle();

      expect(find.text(Routes.initial), findsOneWidget);
      expect(observer.currentRoutes, [Routes.initial]);
    });

    test('does nothing while the navigator is not mounted', () async {
      await service.navigateToNoInternet();
      service.navigateToInitial();

      expect(observer.currentRoutes, isEmpty);
    });
  });
}
