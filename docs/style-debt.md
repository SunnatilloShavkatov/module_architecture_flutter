# Style debt

Old code that differs from the rules in `AGENTS.md`. Never copy it. Fix an item only as its own task, with its tests.
`arch-guard` violations are not here; `scripts/arch_guard_scan.sh --md` writes them to `docs/guard-migration.md`.

| Now | Should be |
|---|---|
| `Dimensions.showSnackBar` in `packages/components` (unused) | delete it; `showErrorMessage` / `showSuccessMessage` |
