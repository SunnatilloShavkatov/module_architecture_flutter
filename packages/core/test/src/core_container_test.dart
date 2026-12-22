import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('CoreContainer exposes the injection and has no router', () {
    const container = CoreContainer();

    expect(container, isA<ModuleContainer>());
    expect(container.router, isNull);
    expect(container.injection, isA<CoreInjection>());
  });
}
