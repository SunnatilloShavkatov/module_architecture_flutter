import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:navigation/navigation.dart';
import 'package:profile/src/router/profile_router.dart';

class _MockInjector extends Mock implements Injector;

void main() {
  group('ProfileRouter', () {
    final routes = const ProfileRouter().getRouters(_MockInjector());

    test('registers pages as CupertinoRoute and the theme chooser as a sheet', () {
      expect(routes, hasLength(3));
      expect(routes[0], isA<CupertinoRoute>().having((r) => r.path, 'path', Routes.editProfile));
      expect(routes[1], isA<CupertinoRoute>().having((r) => r.path, 'path', Routes.settings));
      expect(routes[2], isA<MaterialSheetRoute>().having((r) => r.path, 'path', Routes.chooseThemeModeSheet));
    });

    test('names every route after its path', () {
      for (final route in routes) {
        expect(route.name, route.path);
      }
    });
  });
}
