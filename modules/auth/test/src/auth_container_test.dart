import 'package:auth/auth.dart';
import 'package:auth/src/di/auth_injection.dart';
import 'package:auth/src/router/auth_router.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AuthContainer exposes router and injection', () {
    const container = AuthContainer();

    expect(container, isA<ModuleContainer>());
    expect(container.injection, isA<AuthInjection>());
    expect(container.router, isA<AuthRouter>());
  });
}
