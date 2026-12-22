import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:main/src/router/main_router.dart';
import 'package:navigation/navigation.dart';

class _FakeInjector extends Fake implements Injector;

void main() {
  group('MainRouter', () {
    final shell = const MainRouter().getRouters(_FakeInjector()).single as StatefulShellRoute;

    test('registers one branch per bottom navigation tab', () {
      expect(shell.branches.map((branch) => branch.initialLocation), [
        Routes.mainHome,
        Routes.mainUnits,
        Routes.mainResources,
        Routes.mainMore,
      ]);
    });

    test('every branch has one named root route at its initial location', () {
      for (final branch in shell.branches) {
        final route = branch.routes.single as GoRoute;

        expect(route.path, branch.initialLocation);
        expect(route.name, branch.initialLocation);
      }
    });
  });
}
