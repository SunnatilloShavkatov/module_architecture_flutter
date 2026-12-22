# Contributing Guide

Thank you for your interest in contributing to this project!

This repository follows a **strict modular Clean Architecture** approach with well-defined patterns
and conventions. Please read this document carefully before opening a Pull Request.

---
## 📐 Where the Rules Live

This file describes the **contribution process**. It deliberately does **not** repeat the coding
rules — they live in exactly one place, and a second copy would drift out of sync with the code.

- [`AGENTS.md`](AGENTS.md): structure, naming, bans. Start here.
- [`.agents/skills/`](.agents/skills/): one short recipe per topic (bloc, page, modal, endpoint, module, ui, l10n, test).
- `modules/notifications/`: the reference module. Copy its style instead of inventing your own.

New code starts from the generator (`python3 scripts/gen.py --help`). Most bans are checked by `.claude/hooks/arch-guard.sh`.

---

## ✅ Before You Open a Pull Request

Run the verification gate — it is the same gate CI and the agents use:

```bash
./scripts/verify.sh
```

It runs the architecture guard, `dart format`, `dart analyze` and the tests of the modules you
touched, and finishes in under 10 seconds. For a large or architectural change run the deep pass:

```bash
./scripts/verify.sh --all
```

Useful helpers:

- `./scripts/quick_check.sh` — format + analyze only (~3s)
- `./scripts/test_module.sh <name>` — run one module's test suite
- `./scripts/create_module.sh <name>` — scaffold a new module with all layers
- `python3 scripts/gen.py <kind> <module> <name>` — scaffold a feature, form, sheet or dialog

> **Never** run `flutter build apk` / `flutter build ios` / `gradlew` as part of a change. Builds
> take minutes and are the maintainer's call (`AGENTS.md` §7).

### Checklist

- [ ] I opened the reference file for what I was writing and copied its style.
- [ ] Nothing from the ban table (`AGENTS.md` §4) appears in my diff.
- [ ] New or changed behavior is covered by tests, mirroring `lib/src/` in `test/src/`.
- [ ] `./scripts/verify.sh` is green.
- [ ] The diff is minimal — no unrelated reformatting or drive-by refactors.

---

## 🔄 Contribution Workflow

1. **Fork** the repository
2. **Create** a feature branch: `git checkout -b feature/my-feature`
3. **Follow** architecture rules and code standards
4. **Test** your changes thoroughly
5. **Commit** with clear messages: `git commit -m "feat: add user profile page"`
6. **Push** to your fork: `git push origin feature/my-feature`
7. **Open** a Pull Request with description

### Commit Message Format

```
<type>: <description>

[optional body]
[optional footer]
```

**Types**:

- `feat`: New feature
- `fix`: Bug fix
- `refactor`: Code refactoring
- `docs`: Documentation changes
- `style`: Code style changes (formatting)
- `test`: Adding tests
- `chore`: Maintenance tasks

**Examples**:

```
feat: add user authentication module
fix: resolve null check error in profile page
refactor: extract common widget to components package
docs: update README with new module structure
```

---

## 📚 Additional Resources

- [`docs/README.md`](docs/README.md) — index of the docs
- [`docs/agents.md`](docs/agents.md) — AI agent setup and scripts
- [`docs/style-debt.md`](docs/style-debt.md) — known old code that must not be copied

---

## 🆘 Getting Help

- **Architecture questions**: see [`AGENTS.md`](AGENTS.md) and [`.agents/skills/`](.agents/skills)
- **Code patterns**: copy `modules/notifications`
- **Issues**: Open a GitHub issue with the `question` label

---

## 🙏 Thank You

Your contributions make this project better! By following these guidelines, you help maintain code
quality, consistency, and scalability.

**Remember**:

- Clean Architecture is non-negotiable
- Domain layer stays pure — no Flutter, no JSON, no network
- BLOC calls UseCases, never repositories; BLOC holds no mutable state
- Copy the reference file instead of inventing a style
- `./scripts/verify.sh` must be green before you push

Happy coding! 🚀
