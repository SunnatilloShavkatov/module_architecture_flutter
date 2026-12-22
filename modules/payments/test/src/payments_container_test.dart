import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:payments/payments.dart';
import 'package:payments/src/di/payments_injection.dart';
import 'package:payments/src/router/payments_router.dart';

void main() {
  test('PaymentsContainer exposes router and injection', () {
    const container = PaymentsContainer();

    expect(container, isA<ModuleContainer>());
    expect(container.router, isA<PaymentsRouter>());
    expect(container.injection, isA<PaymentsInjection>());
  });
}
