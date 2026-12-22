import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:system/src/router/system_router.dart';
import 'package:system/system.dart';

void main() {
  test('SystemContainer exposes the router and has no injection', () {
    const container = SystemContainer();

    expect(container, isA<ModuleContainer>());
    expect(container.router, isA<SystemRouter>());
    expect(container.injection, isNull);
  });
}
