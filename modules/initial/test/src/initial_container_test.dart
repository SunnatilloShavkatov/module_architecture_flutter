import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:initial/initial.dart';
import 'package:initial/src/router/initial_router.dart';

void main() {
  test('InitialContainer exposes the router and has no injection', () {
    const container = InitialContainer();

    expect(container, isA<ModuleContainer>());
    expect(container.router, isA<InitialRouter>());
    expect(container.injection, isNull);
  });
}
