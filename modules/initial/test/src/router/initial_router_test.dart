import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:initial/src/router/initial_router.dart';
import 'package:navigation/navigation.dart';

class _FakeInjector extends Fake implements Injector;

void main() {
  test('InitialRouter registers the splash and welcome pages', () {
    final routes = const InitialRouter().getRouters(_FakeInjector());

    expect(routes, everyElement(isA<CupertinoRoute>()));
    expect(routes.map((route) => route.path), [Routes.initial, Routes.welcome]);
    expect(routes.map((route) => route.name), [Routes.initial, Routes.welcome]);
  });
}
