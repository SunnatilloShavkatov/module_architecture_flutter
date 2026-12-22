---
name: test
description: Write or fix tests - bloc, usecase, repository, model, args and widget tests with bloc_test and mocktail. Use for any file under modules/*/test or packages/*/test.
---

The generator already creates tests for its files. Reference: `modules/notifications/test/`.

## Rules

- `test/src/` mirrors `lib/src/`. File: `<source file>_test.dart`.
- Every test file is called from `test/<module>_test.dart`: `import 'src/.../orders_bloc_test.dart' as orders_bloc_test;` and `orders_bloc_test.main();`.
- Mock: `class _MockGetOrders extends Mock implements GetOrders;`. Only plain `class` and `interface class` can be mocked.
- `any()` on a custom type needs `registerFallbackValue(...)` in `setUpAll`.
- Mock variables are `mockGetOrders`; fixtures are `tOrder`, `tOrders`, `tServerFailure`.
- Each usecase, repository method and event: one success and one failure case. Parsing: also a broken or empty map.
- Never delete or loosen an assertion to make a test pass.

## Bloc

```dart
blocTest<OrdersBloc, OrdersState>(
  'emits [loading, failure] when GetOrders fails',
  setUp: () => when(() => mockGetOrders(any())).thenAnswer((_) async => const Left(tServerFailure)),
  build: () => ordersBloc,
  act: (bloc) => bloc.add(const GetOrdersEvent()),
  expect: () => const [OrdersLoadingState(), OrdersFailureState(message: 'Server error')],
);
```

Tests are not run during a turn. Tell the developer: `./scripts/test_module.sh <module>`.
