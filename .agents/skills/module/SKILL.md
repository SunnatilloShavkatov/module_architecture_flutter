---
name: module
description: Create a new feature module or connect modules to each other - container, DI wiring, merge_dependencies, ModuleInteractor, WidgetFactory. Use when adding a module or when one module needs something from another.
---

## New module

1. `./scripts/create_module.sh <name>` creates every layer, one list screen and its tests, and registers the module in
   `MergeDependencies`, its `pubspec.yaml` and `Routes`. Name not plural: add `--entity <singular>`.
2. Ask the developer to run `flutter pub get` in the repository root.

`<name>` is snake_case and names a business area (`orders`), not a screen.

## Boundary

- `pubspec.yaml` of a module lists only `packages/*` and pub packages.
- `lib/<module>.dart` exports only the container.
- The container is known only to `packages/merge_dependencies`.

## Talking to another module

| Need | Contract (`core`) | Registered by the owner |
|---|---|---|
| data or an action | `ModuleInteractor<Result, Params>` | `domain/interactor/` |
| a widget | `WidgetFactory<Args>` | `presentation/<feature>/factory/` |
| a screen | `Routes.x` + args from `navigation` | router |

Owner:

```dart
..registerLazySingleton<ModuleInteractor<int, NoParams>>(
  () => GetUnreadNotificationsCountInteractor(di.get()),
  instanceName: InstanceNameKeys.getUnreadNotificationsCountInteractor,
)
```

Consumer, in its own DI file:

```dart
di.get<ModuleInteractor<int, NoParams>>(instanceName: InstanceNameKeys.getUnreadNotificationsCountInteractor)
```

- The key is added to `InstanceNameKeys` in `core`.
- The type of a shared result or args lives in `core` or `navigation`, never in a module.
- Two modules calling each other in both directions means the logic belongs in a third place. Stop and ask.
