#!/usr/bin/env python3
"""Generate code in the project style from scripts/templates.

  gen.py module  <module>            whole module with one list screen
  gen.py feature <module> <name>     list screen (plural name): entity -> usecase -> bloc -> page, tests
  gen.py form    <module> <name>     submit screen (verb_noun): usecase -> bloc -> page, tests
  gen.py sheet   <module> <name>     bottom sheet with args, test
  gen.py dialog  <module> <name>     confirm dialog

New files come from *.tmpl and never overwrite an existing file. The lines for shared files
(routes, DI, router, repository, tests) come from wire.txt; what cannot be placed is printed.
"""

import argparse
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TEMPLATES = ROOT / "scripts" / "templates"
SNAKE_CASE = re.compile(r"[a-z][a-z0-9]*(_[a-z0-9]+)*")
RESERVED = set(
    "abstract as assert async await base bool break case catch class const continue covariant default deferred do "
    "double dynamic else enum export extends extension external factory false final finally flutter for function get "
    "hide if implements import in int interface is late library list map mixin new null num object of on operator part "
    "required rethrow return sealed set show static string super switch sync test this throw true try typedef var void "
    "when while with yield".split()
)


def fail(message):
    sys.exit(f"gen.py: {message}")


def check_name(name):
    if not SNAKE_CASE.fullmatch(name) or name in RESERVED:
        fail(f"'{name}' is not a valid name: use snake_case and no Dart keyword")
    return name


def pascal(name):
    return "".join(part.capitalize() for part in name.split("_"))


def camel(name):
    return pascal(name)[0].lower() + pascal(name)[1:]


def singular(name):
    for ending, replacement in (("ies", "y"), ("sses", "ss"), ("xes", "x"), ("ches", "ch"), ("shes", "sh")):
        if name.endswith(ending):
            return name.removesuffix(ending) + replacement
    return name[:-1] if name.endswith("s") and not name.endswith("ss") else name


def placeholders(module, name, entity):
    return {
        "{{module}}": module,
        "{{Module}}": pascal(module),
        "{{name}}": name,
        "{{Name}}": pascal(name),
        "{{nameCamel}}": camel(name),
        "{{name-kebab}}": name.replace("_", "-"),
        "{{entity}}": entity,
        "{{Entity}}": pascal(entity),
        "{{entityCamel}}": camel(entity),
    }


def fill(text, values):
    for key, value in values.items():
        text = text.replace(key, value)
    return text


def sort_imports(text):
    """Sort every run of consecutive package imports: the order depends on the module name."""
    result, run = [], []
    for line in [*text.split("\n"), ""]:
        if line.startswith("import 'package:"):
            run.append(line)
            continue
        result += [*sorted(set(run)), line]
        run = []
    return "\n".join(result[:-1])


def add_imports(text, new_lines):
    lines = text.split("\n")
    for new in new_lines:
        if new in lines:
            continue
        kind = new[: len("import 'p")]
        same_kind = [i for i, line in enumerate(lines) if line.startswith(kind)]
        if not same_kind:
            return None
        lines.insert(next((i for i in same_kind if lines[i] > new), same_kind[-1] + 1), new)
    return "\n".join(lines)


def add_block(text, place, anchor, block):
    lines = text.split("\n")
    found = [i for i, line in enumerate(lines) if line.strip() == anchor]
    if not found:
        return None
    at = found[0] + 1 if place == "after" else found[-1]
    return "\n".join([*lines[:at], *block, *lines[at:]])


def wire(kind, values, contents):
    """Apply wire.txt of a kind to `contents` (path -> text). Return the blocks that have no place."""
    manual = []
    for section in fill((TEMPLATES / kind / "wire.txt").read_text(), values).split(">>> ")[1:]:
        header, body = section.split("\n", 1)
        path, place, *anchor = [part.strip() for part in header.split(" | ")]
        block = body.removesuffix("\n").split("\n")
        file = ROOT / path
        text = contents.get(file) or (file.read_text() if file.exists() else None)
        changed = None
        if text is not None:
            changed = add_imports(text, block) if place == "import" else add_block(text, place, anchor[0], block)
        if changed is None:
            manual.append(f"{path}\n{body.strip(chr(10))}")
        else:
            contents[file] = changed
    return manual


def render(kind, values):
    source = TEMPLATES / kind
    target = ROOT / "modules" / values["{{module}}"]
    return {
        target / fill(str(path.relative_to(source)), values).removesuffix(".tmpl"): sort_imports(
            fill(path.read_text(), values)
        )
        for path in sorted(source.rglob("*.tmpl"))
    }


def parse_args():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("kind", choices=["module", "feature", "form", "sheet", "dialog"])
    parser.add_argument("module")
    parser.add_argument("name", nargs="?", help="snake_case; not used by 'module'")
    parser.add_argument("--entity", help="singular entity name when it is not simply the name without 's'")
    return parser.parse_args()


def main():
    args = parse_args()
    module = check_name(args.module)
    if (args.kind == "module") == bool(args.name):
        fail("'module' takes one name, every other kind takes <module> <name>")

    name = check_name(args.name or module).removesuffix(f"_{args.kind}")
    is_list = args.kind in ("module", "feature")
    entity = check_name(args.entity or singular(name)) if is_list else name
    if is_list and entity == name:
        fail(f"'{name}' must be plural, or pass --entity <singular>")

    exists = (ROOT / "modules" / module).exists()
    if args.kind == "module" and (exists or (ROOT / "packages" / module).exists()):
        fail(f"'{module}' already exists")
    if args.kind != "module" and not exists:
        fail(f"modules/{module} does not exist, run: ./scripts/create_module.sh {module}")

    values = placeholders(module, name, entity)
    kinds = ["module", "feature"] if args.kind == "module" else [args.kind]
    contents = {path: text for kind in kinds for path, text in render(kind, values).items()}
    created = list(contents)
    taken = [str(path.relative_to(ROOT)) for path in created if path.exists()]
    if taken:
        fail("these files already exist, nothing was written:\n  " + "\n  ".join(taken))
    manual = [block for kind in kinds for block in wire(kind, values, contents)]

    for path, text in contents.items():
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text)
    dart = shutil.which("dart")
    if dart:
        files = [str(path) for path in contents if path.suffix == ".dart"]
        command = [dart, "format", "--line-length", "120", *files]
        result = subprocess.run(command, check=False, capture_output=True, text=True)
        if result.returncode != 0:
            print(f"dart format failed:\n{result.stderr}", file=sys.stderr)

    shown = [f"modules/{module}/ ({len(created)} files)"] if args.kind == "module" else [
        path.relative_to(ROOT) for path in created
    ]
    print("Created:", *(f"  {path}" for path in shown), sep="\n")
    print("Wired:", *(f"  {path.relative_to(ROOT)}" for path in contents if path not in created), sep="\n")
    if manual:
        print("\nNo place found, add by hand:", *manual, sep="\n\n")
    print("\nNow replace the sample parts:")
    if args.kind in ("module", "feature", "form"):
        print("  - the path in ApiPaths and the `title` field: use the real API")
    print("  - `context.l10n.appName`: use real keys (skill l10n)")
    if args.kind != "module":
        print(f"  - modules/{module}/test: raise `routes.length` in the router test if it is checked")


if __name__ == "__main__":
    main()
