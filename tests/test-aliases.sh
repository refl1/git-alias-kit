#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
GUARD="$ROOT/bin/git-guard"
fail() { echo "not ok: $*" >&2; exit 1; }
pass() { echo "ok: $*"; }

grep -q 'path = aliases.gitconfig' "$ROOT/.gitconfig" || fail '.gitconfig includes aliases'
pass 'config include present'

if ! python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$ROOT/aliases.json"; then
  fail 'aliases.json parses'
fi
pass 'alias catalog parses'

out=$(GIT_GUARD_DRY_RUN=1 "$GUARD" force-push origin feature/login)
[[ "$out" == 'git push --force-with-lease origin feature/login' ]] || fail "unexpected dry-run output: $out"
pass 'dry-run prints leased push'

set +e
"$GUARD" force-push origin main >/dev/null 2>&1
code=$?
set -e
[[ "$code" -eq 4 ]] || fail "protected branch exit code was $code"
pass 'protected branch blocked'

set +e
"$GUARD" force-push --force origin feature/login >/dev/null 2>&1
code=$?
set -e
[[ "$code" -eq 3 ]] || fail "raw force exit code was $code"
pass 'raw force blocked'

set +e
"$GUARD" nope >/dev/null 2>&1
code=$?
set -e
[[ "$code" -eq 2 ]] || fail "usage exit code was $code"
pass 'usage exit code'

echo 'all checks passed'
