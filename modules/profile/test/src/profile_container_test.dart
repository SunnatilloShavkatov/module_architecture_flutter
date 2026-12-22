import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:profile/profile.dart';
import 'package:profile/src/di/profile_injection.dart';
import 'package:profile/src/router/profile_router.dart';

void main() {
  test('ProfileContainer exposes router and injection', () {
    const container = ProfileContainer();

    expect(container, isA<ModuleContainer>());
    expect(container.router, isA<ProfileRouter>());
    expect(container.injection, isA<ProfileInjection>());
  });
}
