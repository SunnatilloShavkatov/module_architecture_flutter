# AGENTS.md

The one rule file for every agent (Claude Code, Codex, Antigravity, Cursor).
On conflict: this file > skills > existing code. Legacy code is listed in `docs/style-debt.md`; never copy it.

## 0. Language

Reply to the user in Uzbek, 3–5 lines plus the touched files. Code, comments, commits and docs are English.

## 1. Workflow

1. Find the task in §5 and open that one skill. Nothing else is required reading.
2. New page, form, sheet, dialog or module: run the generator (§6), then fill in the blanks.
3. Changing existing code: read the file and copy the style of `modules/notifications` (§3).
4. Minimal diff. Do not touch unrelated code. Do not write plans or option lists.
5. A guard message names the exact line to fix. Fix it; do not re-read the file.

Save tokens: search with `rg`, never read a file twice, read only the needed part of files over 400 lines.

## 2. Structure and naming

```
lib/                       app shell
packages/                  core, components, navigation, platform_methods, merge_dependencies (lists all modules)
modules/<m>/lib/src/
  <m>_container.dart       the only export of the module
  di/  router/
  domain/                  entities/ repository/ usecases/ interactor/   (pure Dart)
  data/                    datasource/ models/ repository/
  presentation/<feature>/  <feature>_page.dart  bloc/ mixin/ widgets/ args/
```

A module depends on `packages/*` only, never on another module. Import a package by its barrel, never its `src/`.

| What                      | Name                                                                                          | Declared as                                |
|---------------------------|-----------------------------------------------------------------------------------------------|--------------------------------------------|
| entity / model            | `OrderEntity` / `OrderModel extends OrderEntity`                                              | `class`                                    |
| usecase + params          | `GetOrders` + `GetOrdersParams` (same file)                                                   | `class` + `final class`                    |
| repository, data source   | `OrdersRepository`, `OrdersRemoteDataSource`                                                  | `abstract interface class`                 |
| implementation, api paths | `OrdersRepositoryImpl`, `OrdersApiPaths`                                                      | `final class`                              |
| bloc                      | `OrdersBloc`, handler `_getOrdersHandler`                                                     | `final class`                              |
| event                     | `<Verb><Noun>Event`: `GetOrdersEvent`, `DeleteOrderEvent`                                     | root `sealed`, leaves `final`              |
| state                     | `Orders` + `Initial` `Loading` `Loaded` `Failure` + `State`; an action ends in `SuccessState` | root `sealed`, leaves `final`              |
| page + mixin              | `OrdersPage` + `OrdersMixin` (`part`)                                                         | `class` + `mixin ... on State<OrdersPage>` |

Constructors are always `const new(...)` / `new(this._dep)`, never the class name.
Imports: `dart:` block, blank line, then one alphabetical list of `package:` imports.

## 3. Reference

`modules/notifications` is the style reference for every layer, tests included.

## 4. Bans (most are checked by `arch-guard`)

| Never                                                                    | Use                                                                                        |
|--------------------------------------------------------------------------|--------------------------------------------------------------------------------------------|
| `package:flutter/material.dart`                                          | `package:material_ui/material_ui.dart` + `package:components/components.dart`              |
| `Navigator`, `MaterialPageRoute`                                         | `context.pushNamed(Routes.x)`, `context.pop(value)`                                        |
| `showDialog`, `showModalBottomSheet`, callback in `extra`                | a route that returns a value (skill `modal`)                                               |
| `MediaQuery.of`, `Theme.of`                                              | `context.width/height/padding`, `context.color`, `context.textStyle`                       |
| `EdgeInsets.all(16)`, `SizedBox(height: 16)`                             | `Dimensions.kPaddingAll16`, `Dimensions.kGap16` or `spacing: 16`                           |
| `SafeArea(child: Padding(...))`                                          | `SafeAreaWithMinimum(minimum: Dimensions.kPaddingAll16, child: ...)`                       |
| `Text('literal')`                                                        | `Text(context.l10n.key)`                                                                   |
| `print`, `debugPrint`                                                    | `logMessage('...', error: e, stackTrace: s)`; never log tokens, OTP, card or personal data |
| `fromJson` / `toJson`                                                    | `fromMap` / `toMap`                                                                        |
| list, page or flag stored in a bloc                                      | a field in the page mixin                                                                  |
| `on<Event>()` without `transformer:`, `BlocBuilder` without `buildWhen:` | always write both                                                                          |
| another module in imports or `pubspec.yaml`                              | `ModuleInteractor`, `WidgetFactory`, `Routes` (skill `module`)                             |

Weakening a guard check, a test or a hook to make code pass is not a fix.

## 5. Skills: open only the one you need

`.agents/skills/<name>/SKILL.md`

| Task                                                  | Skill      |
|-------------------------------------------------------|------------|
| bloc, event, state, transformer                       | `bloc`     |
| page, mixin, list, pagination, form                   | `page`     |
| bottom sheet, dialog, route, args                     | `modal`    |
| API call: data source, model, repository, usecase, DI | `endpoint` |
| new module, talking to another module                 | `module`   |
| spacing, colors, text styles, widgets                 | `ui`       |
| user-facing text                                      | `l10n`     |
| tests                                                 | `test`     |
| guard message, new guard check                        | `guard`    |
| websocket, audio, long-lived client                   | `service`  |
| code inside `packages/*`                              | `packages` |

## 6. Generator

```
python3 scripts/gen.py feature <module> <name>   # list: entity → model → usecase → bloc → page + tests
python3 scripts/gen.py form    <module> <name>   # submit form: usecase with params → bloc → page + test
python3 scripts/gen.py sheet   <module> <name>   # bottom sheet with args
python3 scripts/gen.py dialog  <module> <name>   # confirm dialog
./scripts/create_module.sh <name>                # whole module, wired into the app
```

Feature names are plural (`orders`), form names are verb + noun (`add_order`). It never overwrites a file. It also adds the
route, DI, router, repository and test lines to the shared files and prints any line it could not place.

## 7. Turn policy

Banned during a turn: `flutter analyze|test|build|clean|pub get`, `dart analyze|test`, `dart format .`,
`dart fix --apply`, `./scripts/verify.sh`, `./scripts/test_module.sh`. They run in the Stop hook, pre-merge and CI.
The one allowed check (about 1 s): `bash scripts/arch_guard_scan.sh --changed`. Run it before finishing if your
agent has no hooks. The developer runs `./scripts/verify.sh`.
