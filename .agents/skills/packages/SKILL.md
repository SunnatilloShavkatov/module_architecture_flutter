---
name: packages
description: Add or change shared code in packages/core, components, navigation, platform_methods or merge_dependencies - widgets, theme colors, Dimensions, constants, storage keys, shared entities.
---

| Code | Package |
|---|---|
| widget, button, theme, `Dimensions` | `components` |
| `Either`, `Failure`, usecase base, network, l10n, constants, DI contracts | `core` |
| `Routes`, page routes, shared args | `navigation` |
| native channel | `platform_methods` |
| list of modules | `merge_dependencies` |

## Rules

- Code moves to a package when a second module needs it. Until then it stays in the module.
- A package never imports a module. The packages do not depend on each other, except `merge_dependencies`.
- Every public file is exported in the barrel (`components.dart`, `core.dart`), alphabetically.
- No module names, texts or business rules in a package.
- Changing an API: find the users with `rg` and fix them in the same change.
- Logic has a test at the same path under `test/src/`.

## Where constants go

- Storage key: `core/lib/src/constants/storage_keys.dart`. Tokens and personal data use secure storage only.
- Limits and shared values: `core/lib/src/constants/constants.dart`. DI names: `instance_name_keys.dart`.
- Spacing or radius: `components/lib/src/utils/dimensions.dart`, only when used more than once.

## New color: six places

`AppPalette` in `app_palette.dart`, then in `theme_colors.dart`: field, constructor, `light`, `dark`, `copyWith` + `lerp`.
