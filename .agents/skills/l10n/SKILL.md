---
name: l10n
description: Add or change user-facing text and translations (en, uz, ru .arb files). Use whenever a screen, button, message or validation error shows text.
---

1. Look for an existing key: `rg -i '<text>' packages/core/lib/src/l10n/app_en.arb`.
2. Add the key to all three files: `app_en.arb`, `app_uz.arb`, `app_ru.arb` in `packages/core/lib/src/l10n/`.
3. Use `context.l10n.<key>`.
4. Do not edit `app_localizations*.dart`. Ask the developer to run `cd packages/core && flutter gen-l10n`.

Keys are camelCase and say what the text is: `ordersTitle`, `orderDeleteConfirm`.

Values go through placeholders, described only in `app_ru.arb` (the template file):

```json
"greetingUser": "Hello, {name}!",
"@greetingUser": {"placeholders": {"name": {"type": "String"}}}
```

`Text(context.l10n.greetingUser(user.name))`. Never join translated parts with `'${...} ${...}'`; word order differs by language.

A brand name that is never translated: `// arch-guard: allow l10n-text — brand name` in the first lines of the file.
