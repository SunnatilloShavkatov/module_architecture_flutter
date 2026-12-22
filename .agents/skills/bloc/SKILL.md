---
name: bloc
description: Write or change a bloc, its events, states, handlers and transformers in modules/*/presentation. Use for any bloc, event, state or transformer task.
---

New feature: `python3 scripts/gen.py feature <module> <name>` creates bloc + event + state + test. Use `form` for a submit bloc.
Reference: `modules/notifications/lib/src/presentation/notifications/bloc/`.

## Rules

- A bloc keeps no data. Lists, page number and flags live in the page mixin; a state carries only the payload of this emission.
- Dependencies are private `final` usecases passed by position: `new(this._getOrders)`. Never a repository.
- Event and state files are `part of` the bloc file. Roots are `sealed class ... extends Equatable`, leaves `final class`.
- Transformers and `Either` come from `package:core/core.dart` (no `bloc_concurrency`, no `dartz`).
- One bloc with several flows: one `sealed` subfamily per flow (`OrdersListState`, `OrdersActionState`), so `buildWhen` can filter by type.
- A handler that emits loading starts with a guard. `fold`: failure first, success second.

| Event | Transformer |
|---|---|
| read: GET, refresh, next page | `droppable()` |
| write: POST, PUT, DELETE, submit | `throttle()` |
| search field | `debounce(isBlocClosed: () => isClosed)` |

## Handler

```dart
on<GetOrdersEvent>(_getOrdersHandler, transformer: droppable());

Future<void> _getOrdersHandler(GetOrdersEvent event, Emitter<OrdersState> emit) async {
  if (state is OrdersLoadingState) {
    return;
  }
  emit(const OrdersLoadingState());
  final result = await _getOrders(GetOrdersParams(page: event.page));
  result.fold(
    (failure) => emit(OrdersFailureState(message: failure.message)),
    (orders) => emit(OrdersLoadedState(orders: orders)),
  );
}
```

Pagination: a second event `GetPaginatedOrdersEvent(page)` with `OrdersPaginationLoadingState` and `OrdersPaginationLoadedState`.
The mixin decides when the list has ended (skill `page`).

Payments: the server must deduplicate; `throttle()` only stops double taps. Send an idempotency key when the API has one.
