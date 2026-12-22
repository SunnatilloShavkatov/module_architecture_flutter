import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home/src/router/home_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockInjector extends Mock implements Injector;

void main() {
  test('HomeRouter returns no routes because the page is handed off through PageFactory', () {
    expect(const HomeRouter().getRouters(_MockInjector()), isEmpty);
  });
}
