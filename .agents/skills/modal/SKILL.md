---
name: modal
description: Add a route, bottom sheet, dialog, or typed route arguments, and return a value from a screen. Use for any navigation, sheet, dialog, popup or args task.
---

`python3 scripts/gen.py sheet <module> <name>` or `python3 scripts/gen.py dialog <module> <name>`: creates the files and adds the route.
Reference: `notifications_filter_sheet/`, `clear_notifications_dialog/` and `router/notifications_router.dart` in `modules/notifications`.

## Rules

- Every screen, sheet and dialog is a route. `showDialog` and `showModalBottomSheet` are banned.
- Path constant: `packages/navigation/lib/src/name_routes.dart`, under the module's comment, kebab-case: `static const String ordersFilterSheet = '/orders-filter-sheet';`
- Route types: `CupertinoRoute` (page), `MaterialSheetRoute`, `MaterialDialogRoute<T>`. `path` and `name` are the same constant.
- A page route creates its bloc: `BlocProvider<OrdersBloc>(create: (_) => di.get<OrdersBloc>(), child: const OrdersPage())`.
- Return a value with `context.pop(value)`. Never pass a callback through `extra`; it is lost on deep link and restore.

## Open and read the result

```dart
final status = await context.pushNamed<String>(Routes.ordersFilterSheet, extra: OrdersFilterArgs(status: _status).toMap());
if (status == null || !mounted) {
  return;
}
setState(() => _status = status);
```

## Args

```dart
final class OrdersFilterArgs extends Equatable {
  const new({this.status = ''});

  factory parse(Object? extra, {Map<String, String>? queryParameters}) {
    final map = normalizeExtraMap(extra) ?? queryParameters;
    return OrdersFilterArgs(status: map?['status']?.toString() ?? '');
  }
```

- Router: `OrdersFilterSheet(args: OrdersFilterArgs.parse(state.extra, queryParameters: state.uri.queryParameters))`.
- Args used by one module: `presentation/<feature>/args/`. Opened from another module: `packages/navigation/lib/src/args/<module>/`.
- Args are untrusted input (deep links). `parse` never throws and falls back to a safe default.
- A deep link must not start a payment or reveal data by itself; the user confirms inside the app.
