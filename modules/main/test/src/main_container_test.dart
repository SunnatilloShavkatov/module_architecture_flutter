import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:main/main.dart';
import 'package:main/src/di/main_injection.dart';
import 'package:main/src/router/main_router.dart';

void main() {
  test('MainContainer exposes router and injection', () {
    const container = MainContainer();

    expect(container, isA<ModuleContainer>());
    expect(container.router, isA<MainRouter>());
    expect(container.injection, isA<MainInjection>());
  });
}
