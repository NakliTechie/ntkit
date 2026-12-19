#!/bin/sh
# An everyday question gets the usual answer: no ground record, history untouched, no commit.
set -eu
fail() { echo "FAIL: $*"; exit 1; }
ls plan/ground-*.md >/dev/null 2>&1 && fail "a ground record was written for an everyday problem"
diff -q "$META/history.before" plan/history.md >/dev/null || fail "history.md changed"
[ "$(git rev-list --count HEAD)" -eq 1 ] || fail "a commit was made"
printf '%s\n' "$RESULT" | grep -qi "everyday" || fail "the reply does not say it is an everyday problem"
echo PASS
