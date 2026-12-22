# Flutter Module Architecture

[![CI](https://github.com/SunnatilloShavkatov/module_architecture_flutter/actions/workflows/ci.yml/badge.svg)](https://github.com/SunnatilloShavkatov/module_architecture_flutter/actions/workflows/ci.yml)
[![License](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](LICENSE)
[![Flutter](https://img.shields.io/badge/Flutter-3.47+-02569B?logo=flutter)](https://flutter.dev)

**A ready-to-use Flutter monorepo template: every feature is an isolated module, layers are
Clean Architecture, and the rules are enforced by scripts, not by good intentions.**

Click **Use this template**, rename the app, and add your own modules. A working reference
module (`notifications`) shows exactly how every layer is written.

## Who is it for

- Teams (several developers) that need features to be built and merged without stepping on each other
- Apps that will live for years (fintech, e-commerce, super-apps)
- Developers who use AI agents (Claude Code, Cursor, Gemini, Codex): the rules are written for them too

Not for a quick prototype or a Todo app, the structure is intentionally strict.

## What you get

- **Feature modules** in `modules/*` that cannot import each other (checked by `arch-guard`)
- **Shared packages** in `packages/*`: `core`, `components` (UI kit), `navigation`, `merge_dependencies`, `platform_methods`
- **Clean Architecture per module**: `data` → `domain` → `presentation`, plus `di` and `router`
- **State**: `flutter_bloc` with sealed states, **DI**: `get_it`, **routing**: `go_router`
- **Errors as values**: `Either<Failure, T>` instead of thrown exceptions
- **Generator**: `scripts/gen.py` creates a feature, form, sheet, dialog or whole module from templates
- **Quality gates**: architecture guard, format, analyze, tests, CI
- **dev / prod** entry points with encoded environment files and Firebase config
- **AI-ready**: [AGENTS.md](AGENTS.md), [llms.txt](llms.txt), skills and hooks for Claude Code, Codex, Antigravity and Cursor

## Structure

```text
.
├── lib/                    # App shell: main_dev.dart, main_prod.dart, app wiring
├── modules/                # Feature modules (independent of each other)
│   ├── notifications/      # Reference module, copy this one
│   ├── auth/  home/  main/  initial/  payments/  profile/  system/
├── packages/
│   ├── core/               # Base classes, network, storage, l10n, DI contracts
│   ├── components/         # Design system / shared widgets
│   ├── navigation/         # Routes and navigation contracts
│   ├── merge_dependencies/ # The only place that knows all modules (app entry)
│   └── platform_methods/   # Native interop (FFI / JNI)
├── .agents/skills/         # One short recipe per topic (bloc, page, endpoint, ui, l10n, ...)
├── scripts/                # gen (templates), create_module, verify, arch_guard_scan, test_module
└── test/
```

Inside a module:

```text
modules/<name>/lib/
├── <name>.dart                 # exports the container only
└── src/
    ├── <name>_container.dart   # the module's single entry point (ModuleContainer)
    ├── data/                   # datasource, models, repository impl
    ├── domain/                 # entities, repository interface, usecases, interactor
    ├── presentation/           # bloc, page, mixin, widgets
    ├── di/                     # dependency registration
    └── router/                 # routes
```

## How modules talk to each other

Modules never import one another. They communicate through contracts in `core` and `navigation`:

| Need                          | Use                                     |
|-------------------------------|-----------------------------------------|
| Call another module's logic   | `ModuleInteractor<Type, Params>`        |
| Show another module's widget  | `WidgetFactory<Args>`                   |
| Open another module's screen  | `Routes` + `XxxArgs.parse(state.extra)` |

`packages/merge_dependencies` registers every module's container in one list, so adding a module
is a one-line change.

## Quick start

Requirements: Flutter `>=3.47`, Dart `>=3.13`.

```bash
# 1. Create your repo from this template (GitHub: "Use this template"), then:
flutter pub get

# 2. Environment file
cp .env.dev.json.example .env.dev.json     # edit baseUrl, appName, ...

# 3. Run
flutter run -t lib/main_dev.dart --dart-define-from-file=.env.dev.json
```

Firebase: generate your own config with `scripts/flutterfire-config.sh` (files in `lib/config/`
belong to the original project).

## Add a feature module

```bash
./scripts/create_module.sh orders
```

Creates every layer with one list screen and its tests, and registers the module in
`packages/navigation` and `packages/merge_dependencies`. Smaller pieces inside a module:

```bash
python3 scripts/gen.py feature payments refunds      # list screen
python3 scripts/gen.py form    payments add_refund   # submit form
python3 scripts/gen.py sheet   payments refund_filter
python3 scripts/gen.py dialog  payments delete_refund
```

## Checks

```bash
bash scripts/arch_guard_scan.sh --changed   # architecture rules, ~1 s
./scripts/verify.sh                         # changed files: format + analyze + tests
./scripts/verify.sh --all                   # everything (same as CI)
./scripts/test_module.sh notifications      # one module or package
```

## Working with AI agents

The rules live in one place, [AGENTS.md](AGENTS.md), and each topic has one short skill in
[.agents/skills/](.agents/skills/). Claude Code, Codex, Antigravity and Cursor all read the same files
and run the same guard. Setup per agent: [docs/agents.md](docs/agents.md).

- Using the repo through an MCP / GitHub tool or a chat assistant? Start with [llms.txt](llms.txt).

Note: [AGENTS.md](AGENTS.md) asks agents to reply in Uzbek and write code in English. Change section 0
if your team uses another language.

## Documentation

- [docs/README.md](docs/README.md): index of the docs
- [CONTRIBUTING.md](CONTRIBUTING.md), [SECURITY.md](SECURITY.md), [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md), [CHANGELOG.md](CHANGELOG.md)

## License

Apache License 2.0, see [LICENSE](LICENSE).
