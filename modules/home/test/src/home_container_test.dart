import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home/home.dart';
import 'package:home/src/di/home_injection.dart';
import 'package:home/src/router/home_router.dart';

void main() {
  test('HomeContainer exposes router and injection', () {
    const container = HomeContainer();

    expect(container, isA<ModuleContainer>());
    expect(container.router, isA<HomeRouter>());
    expect(container.injection, isA<HomeInjection>());
  });
}
