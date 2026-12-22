# arch-guard spec

Source for `.claude/hooks/arch-guard.sh`. Needed only when you change the guard. To fix a message, use the skill `guard`.

Scope: `modules/*/lib` (all checks) and `packages/*/lib` (checks marked P). Tests and generated files are skipped.

## 1. Path table

Matches `RULES` in the script character for character; first match wins. Check: `bash .claude/hooks/arch-guard-selftest.sh`.

| path_marker | allowed_suffixes | class_suffix |
|---|---|---|
| `@src_root` | `_container,_factory` | `Container,Factory` |
| `@presentation_root` | `_page,_sheet,_dialog,_widget` | `Page,Sheet,Dialog,Widget` |
| `/src/data/models/` | `_model` | `Model` |
| `/src/data/datasource/` | `_source,_impl,_api_paths,_datasource` | `Source,Impl,ApiPaths,DataSource` |
| `/src/data/repository/` | `_impl` | `RepositoryImpl` |
| `/src/domain/repository/` | `_repository` | `Repository` |
| `/src/domain/interactor/` | `_interactor` | `Interactor` |
| `/src/di/` | `_injection` | `Injection` |
| `/src/router/` | `_router` | `Router` |
| `/bloc/` | `_bloc,_event,_state` | `Bloc,Event,State` |
| `/mixin/` | `_mixin` | `Mixin` |
| `/args/` | `_args` | `Args` |

`@src_root` is a file directly in `lib/src/`; `@presentation_root` is a file directly in `presentation/<feature>/`.

## 2. Other checks

- Imports (P): no relative imports, no foreign `src/`, no other module, no `flutter/material.dart`, `dart:` first, then `package:` alphabetically.
- `pubspec.yaml` (P): no dependency on a module, except in `merge_dependencies`.
- Banned calls (P): `MediaQuery.of`, `print`, `debugPrint`, `fromJson`, `toJson`.
- Banned calls: `Theme.of`, `EdgeInsets.all`, `Navigator.push/pop`, `MaterialPageRoute`, `showDialog`, `showModalBottomSheet`, `SizedBox` as spacing.
- Constructors are `const new(...)`, not `const ClassName(...)` (P).
- The package barrel is alphabetical (P).
- `Text('literal')` in `presentation/`.
- `buildWhen:` on every `BlocBuilder` and `BlocConsumer`.
- Bloc: `part` files, `transformer:` on every `on<Event>()`, `_xHandler` names, no mutable fields, private dependencies.
- Event and state: `part of`, root is a `sealed class`. Mixin: `mixin XMixin on State<...>`.

## 3. Opt-outs

- `// arch-guard: allow <id> — <reason>`: `l10n-text`, `bloc-mutable`, `bloc-public-dep`, `build-when`, `import-order`.
- `// arch-guard: ignore — <reason>` in the first 3 lines skips the whole file.

## 4. Adding a check

A check is added only when the whole repository already passes it, it looks at one file, and its message says what to write instead.
