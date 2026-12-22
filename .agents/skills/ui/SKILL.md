---
name: ui
description: Build or change widgets - spacing, padding, radius, colors, text styles, buttons, loaders and shared components. Use for any layout or styling task in modules/*/presentation.
---

Import `package:material_ui/material_ui.dart` and `package:components/components.dart`.
Tokens live in `packages/components/lib/src/utils/dimensions.dart` and `.../theme/`. Search there with `rg` before adding one.

| Need | Token |
|---|---|
| gap | `spacing: 12` in `Column`/`Row`, or `Dimensions.kGap{2,3,4,6,8,12,16,20,24,32,40}` |
| padding | `Dimensions.kPaddingAll{4,6,8,10,12,16,24}`, `kPaddingHor{4,6,10,12,16}`, `kPaddingVertical16`, `kPaddingHor16Ver{4,8,12}` |
| radius | `Dimensions.kBorderRadius{2,4,6,8,12,16,24,48,64}` |
| color | `context.color.*`, then `context.colorScheme.*` |
| text | `context.textStyle.defaultW{weight}x{size}`, color with `.copyWith(color: ...)` |
| screen size | `context.width`, `context.height`, `context.padding`, `context.viewInsets` |

`kRadius8` and `kRadius12` are `Radius`, not `BorderRadius`. For `borderRadius:` use `kBorderRadius*`.

| Need | Widget |
|---|---|
| main button | `CustomLoadingButton(isLoading:, onPressed:, child:)` |
| loader | `CustomCircularProgressIndicator` |
| full-screen blocking loader | `ModalProgressHUD` |
| page body, sheet, bottom bar | `SafeAreaWithMinimum(minimum: Dimensions.kPaddingAll16, child: ...)` |
| network image | `CustomCachedNetworkImage` |
| message | `showErrorMessage`, `showSuccessMessage`, `showInfoMessage` |

## Rules

- Never `SafeArea` + `Padding`: use `SafeAreaWithMinimum`. It adds `minimum` to the system inset.
- No `Color(0xFF...)`, `Colors.white` or raw `TextStyle(...)` in a module.
- Lists that can grow use `ListView.builder` or `.separated`, not a `Column` in a scroll view.
- `const` wherever possible. Split a big `build` into widget classes, not `_buildX()` methods.
- New token or shared widget: skill `packages`.
