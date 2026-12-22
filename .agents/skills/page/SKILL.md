---
name: page
description: Write or change a screen in modules/*/presentation - page widget, mixin, list, pagination, pull to refresh, form and validation. Use for any page, mixin, widget state or setState task.
---

New list screen: `python3 scripts/gen.py feature <module> <name>`. New submit screen: `python3 scripts/gen.py form <module> <name>`.
Reference: `modules/notifications/lib/src/presentation/notifications/` (`notifications_page.dart`, `mixin/notifications_mixin.dart`).

## Who does what

- **Page**: layout only. `initState` sends the first event, `dispose` calls `_disposeMixin()`.
- **Mixin** (`part of '../x_page.dart'`): controllers, data, flags, listener, button handlers, derived getters.
- **Bloc**: calls usecases and emits.

Mixin members keep fixed names: `bloc` getter, `_handleStates(context, state)`, `_scrollListener`, `_submitPressed`, `_disposeMixin`.

## Rules

- Side effects (snack bar, navigation, saving data into the mixin) go in the listener, never in `build`.
- Every `BlocBuilder` has `buildWhen: (_, curr) => curr is XListState`; a submit button: `(prev, curr) => curr is XLoadingState || prev is XLoadingState`.
- Loader and error come from the state type, not from an `_isLoading` flag.
- `setState` only for local UI: password visibility, selected chip, checkbox. Not for data that came with a bloc state.
- A value that can be computed is a getter, not a field.
- After every `await`: `if (!mounted) return;` before using `context`.
- Messages: `showErrorMessage(context, message: state.message)`, `showSuccessMessage(...)`.
- A widget used once and shorter than about 40 lines stays in the page. Bigger or reused: own class in `widgets/`. No `_buildX()` methods.

## Pagination (mixin)

```dart
List<OrderEntity> _orders = [];
int _page = 1;
bool _isLastPage = false;

void _addPage(List<OrderEntity> orders) {
  _orders = _page == 1 ? orders : {..._orders, ...orders}.toList();
  _isLastPage = orders.length < Constants.defaultPageLimit;
  _page++;
}
```

On `OrdersLoadedState` the mixin sets `_page = 1` before `_addPage`, so a refresh only sends `GetOrdersEvent`. `_scrollListener` returns early when `_isLastPage`.

## Form (mixin)

`_formKey`, `late final` controllers, validators returning `context.l10n.*` or `null`, and `_submitPressed` that validates before `bloc.add`.
Button: `CustomLoadingButton(isLoading: state is XLoadingState, onPressed: _submitPressed, child: ...)`.
