---
name: guard
description: Fix arch-guard messages or change the architecture guard itself. Use when a hook or CI prints "arch-guard:" or when adding a check.
---

## Fix a message

1. `bash scripts/arch_guard_scan.sh --changed` prints `<file>` and the rule.
2. Change exactly that line. The message says what to write instead.
3. Repeat until it is clean.

Do not move code to another file, rename things or edit the guard to silence it.

## Exception (last resort, reason required)

- One rule: `// arch-guard: allow <id> — <reason>`. Ids: `l10n-text`, `bloc-mutable`, `bloc-public-dep`, `build-when`, `import-order`.
- Whole parked file: `// arch-guard: ignore — <reason>` in the first 3 lines.

Tell the user about every exception you add.

## Change the guard

1. Spec first: `docs/guard-spec.md`. Its path table must match `RULES` in `.claude/hooks/arch-guard.sh`.
2. Add the check to `arch-guard.sh`. It must pass on the whole repository.
3. `bash .claude/hooks/arch-guard-selftest.sh` and `bash scripts/arch_guard_scan.sh`.
