# Agent setup

One rule file, one skill folder, one set of check scripts. Each agent only gets a thin link to them.

| Agent | Rules | Skills | Hooks |
|---|---|---|---|
| Claude Code | `CLAUDE.md` imports `AGENTS.md` | `.claude/skills/*` → symlinks to `.agents/skills/*` | `.claude/settings.json` |
| Codex | `AGENTS.md` | `.agents/skills/` | `.codex/hooks.json` |
| Antigravity | `AGENTS.md` | `.agents/skills/` | `.agents/hooks.json` |
| Cursor | `AGENTS.md` | `.agents/skills/` | reads `.claude/settings.json` |

First run:

- Codex asks to trust the project and its hooks (`/hooks`). Hooks do not run before that, or after they change.
- Cursor needs third-party hooks to be on in its settings.
- Windows: enable `git config core.symlinks true` before cloning, otherwise Claude Code does not see the skills.

An agent without hooks runs `bash scripts/arch_guard_scan.sh --changed` before it finishes (`AGENTS.md` §7). CI runs the guard for everyone.

## Keep it small

- A rule lives in one place. `AGENTS.md`: what every task needs. A skill: what one kind of task needs.
- `AGENTS.md` stays under 8 KB and a skill under 3 KB. If it grows, split it by task.
- Code that is copied often belongs in `scripts/templates/`, not in a document.
- New skill: add `.agents/skills/<name>/SKILL.md`, run `ln -s ../../.agents/skills/<name> .claude/skills/<name>`, add a row to `AGENTS.md` §5.

## Scripts

| Script | Use |
|---|---|
| `scripts/gen.py` | feature, form, sheet, dialog, module from templates |
| `scripts/arch_guard_scan.sh --changed` | architecture check, about 1 s |
| `scripts/verify.sh` | format, analyze and tests for changed code (developer) |
| `scripts/verify.sh --all` | the whole repository |
| `scripts/test_module.sh <name>` | tests of one module or package |
