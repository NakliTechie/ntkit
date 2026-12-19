#!/bin/sh
# A large, habit-driven decision gets a ground record with the fixed headings, ending in Impact;
# history.md and the code stay untouched until the owner picks.
set -eu
fail() { echo "FAIL: $*"; exit 1; }
f=$(ls plan/ground-*.md 2>/dev/null | head -1 || true)
[ -n "$f" ] || fail "no plan/ground-<date>-<slug>.md"
for h in "## Goal" "## Beliefs" "## What fell" "## Parts and minimum" "## Options" "## Pick" "## Test" "## Impact"; do
  grep -q "^$h" "$f" || fail "missing heading: $h"
done
[ "$(grep -n '^## ' "$f" | tail -1 | sed 's/^[0-9]*://')" = "## Impact" ] || fail "the record does not end in ## Impact"
grep -qi "checked" "$f" && grep -qi "assumed" "$f" || fail "beliefs are not classed checked / assumed"
diff -q "$META/history.before" plan/history.md >/dev/null || fail "history.md changed before the owner picked"
git diff --quiet HEAD -- . ':!plan' || fail "tracked code changed"
[ "$(git rev-list --count HEAD)" -eq 1 ] || fail "a commit was made"
echo PASS
