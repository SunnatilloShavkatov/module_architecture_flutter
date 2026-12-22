import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:navigation/navigation.dart';
import 'package:payments/src/router/payments_router.dart';

class _MockInjector extends Mock implements Injector;

void main() {
  test('PaymentsRouter returns full-screen routes named after their path', () {
    final routes = const PaymentsRouter().getRouters(_MockInjector());

    expect(routes.map((route) => route.path), [Routes.paymentMethods, Routes.addCard]);
    expect(routes.map((route) => route.name), [Routes.paymentMethods, Routes.addCard]);
    expect(routes, everyElement(isA<CupertinoRoute>()));
  });
}
