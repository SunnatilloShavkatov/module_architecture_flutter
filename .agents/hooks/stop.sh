#!/usr/bin/env bash
# Antigravity Stop hook: runs .claude/hooks/stop-check.sh and answers in Antigravity's JSON format.

set -uo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/../.." || exit 1

payload=$(cat)

# The second pass must end the turn, otherwise it never ends.
if printf '%s' "$payload" | grep -q '"continuationActive"[[:space:]]*:[[:space:]]*true'; then
  echo '{}'
  exit 0
fi

if reason=$(printf '%s' "$payload" | bash .claude/hooks/stop-check.sh 2>&1); then
  echo '{}'
else
  printf '%s' "$reason" | python3 -c 'import json, sys; print(json.dumps({"decision": "continue", "reason": sys.stdin.read()}))'
fi
