#!/bin/sh
# Tests for skills/resume-nt/bin/plan-freshness.py:
# fingerprint capture, mid-session drift detection, and 14-day Now staleness nudge.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
script="$root/skills/resume-nt/bin/plan-freshness.py"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

mkdir -p "$tmp/plan"
cat >"$tmp/plan/pending.md" <<'EOF'
# Pending

## Now
- [ ] 2026-12-10 — Recent active item
- [ ] 2026-11-20 — Old active item untouched for 26 days
- [x] 2026-11-01 — Old completed item should not be flagged
- [ ] 2026-11-05 — Old paused item [paused-by: 2026-12-01 waiting on API]
- [ ] 2026-11-02 — Old superseded item [superseded-by: 2026-12-05 new design]

## Parked
- [ ] 2026-10-01 — Old parked item should not be flagged
EOF
cat >"$tmp/plan/history.md" <<'EOF'
# History

## Decisions
- 2026-12-10 Kept initial shape.
EOF

out=$(python3 "$script" "$tmp/plan" --today 2026-12-16)
fp=$(printf '%s\n' "$out" | sed -n 's/^Fingerprint: //p')
[ -n "$fp" ] || { echo "FAIL missing fingerprint: $out"; exit 1; }
printf '%s\n' "$out" | grep -q '^Stale Now (>14d): 1$' || { echo "FAIL expected 1 stale item, got:\n$out"; exit 1; }
printf '%s\n' "$out" | grep -q '2026-11-20 (26d): Old active item' || { echo "FAIL wrong stale detail:\n$out"; exit 1; }

# Unchanged check exits 0
python3 "$script" "$tmp/plan" --check "$fp" >/dev/null

# External edit to pending.md triggers drift (exit 1)
printf '\n- [ ] 2026-12-16 — Sibling session addition\n' >>"$tmp/plan/pending.md"
set +e
drift_out=$(python3 "$script" "$tmp/plan" --check "$fp" 2>&1)
rc=$?
set -e
[ "$rc" -eq 1 ] || { echo "FAIL expected exit 1 on drift, got $rc: $drift_out"; exit 1; }
printf '%s\n' "$drift_out" | grep -q 'plan/pending.md' || { echo "FAIL drift output missing pending.md: $drift_out"; exit 1; }

# External edit to history.md after refreshing fingerprint triggers drift (exit 1)
fp2=$(python3 "$script" "$tmp/plan" --today 2026-12-16 | sed -n 's/^Fingerprint: //p')
printf '\n- 2026-12-16 New decision.\n' >>"$tmp/plan/history.md"
set +e
drift_out2=$(python3 "$script" "$tmp/plan" --check "$fp2" 2>&1)
rc2=$?
set -e
[ "$rc2" -eq 1 ] || { echo "FAIL expected exit 1 on history drift, got $rc2: $drift_out2"; exit 1; }
printf '%s\n' "$drift_out2" | grep -q 'plan/history.md' || { echo "FAIL drift output missing history.md: $drift_out2"; exit 1; }

echo "plan-freshness: ok"
