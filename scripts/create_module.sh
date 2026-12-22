#!/usr/bin/env bash
# create_module.sh <name> [--entity <singular>] — new module from scripts/templates, wired into the app.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
. "${REPO_DIR}/scripts/_flutter_env.sh"
ensure_flutter_on_path

python3 "${REPO_DIR}/scripts/gen.py" module "$@"

echo "Running flutter pub get..."
(cd "${REPO_DIR}/modules/$1" && flutter pub get >/dev/null)
echo "Module '$1' is ready."
