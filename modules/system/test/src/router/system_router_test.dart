import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:navigation/navigation.dart';
import 'package:system/src/router/system_router.dart';

class _FakeInjector extends Fake implements Injector;

void main() {
  test('SystemRouter registers the no internet page', () {
    final route = const SystemRouter().getRouters(_FakeInjector()).single;

    expect(route, isA<CupertinoRoute>());
    expect(route.path, Routes.noInternet);
    expect(route.name, Routes.noInternet);
  });
}
