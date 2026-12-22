import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:navigation/navigation.dart';

Route<void> _route(String? name) => PageRouteBuilder<void>(
  settings: RouteSettings(name: name),
  pageBuilder: (_, _, _) => const SizedBox.shrink(),
);

void main() {
  late RouteNavigationObserver observer;

  setUp(() => observer = RouteNavigationObserver());

  group('RouteNavigationObserver', () {
    test('tracks pushed and popped routes in order', () {
      observer
        ..didPush(_route('/a'), null)
        ..didPush(_route('/b'), null);
      expect(observer.currentRoutes, ['/a', '/b']);

      observer.didPop(_route('/b'), null);
      expect(observer.currentRoutes, ['/a']);
    });

    test('forgets removed routes', () {
      observer
        ..didPush(_route('/a'), null)
        ..didPush(_route('/b'), null)
        ..didRemove(_route('/a'), null);

      expect(observer.currentRoutes, ['/b']);
    });

    test('swaps replaced routes', () {
      observer
        ..didPush(_route('/a'), null)
        ..didReplace(newRoute: _route('/b'), oldRoute: _route('/a'));

      expect(observer.currentRoutes, ['/b']);
    });

    test('ignores routes without a name', () {
      observer
        ..didPush(_route('/a'), null)
        ..didPush(_route(null), null)
        ..didPop(_route(null), null)
        ..didRemove(_route(null), null)
        ..didReplace(newRoute: _route(null), oldRoute: _route(null));

      expect(observer.currentRoutes, ['/a']);
    });

    testWidgets('follows a real router', (tester) async {
      final router = GoRouter(
        observers: [observer],
        routes: [
          for (final path in const [Routes.initial, Routes.login, Routes.settings])
            CupertinoRoute(path: path, name: path, builder: (_, _) => Text(path)),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      expect(observer.currentRoutes, [Routes.initial]);

      router.push<void>(Routes.settings).ignore();
      await tester.pumpAndSettle();
      expect(observer.currentRoutes, [Routes.initial, Routes.settings]);

      router.pop();
      await tester.pumpAndSettle();
      expect(observer.currentRoutes, [Routes.initial]);

      router.goNamed(Routes.login);
      await tester.pumpAndSettle();
      expect(observer.currentRoutes, [Routes.login]);
    });
  });
}
