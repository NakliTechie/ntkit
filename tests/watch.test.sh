#!/bin/sh
# Unit tests for skills/notify-nt/bin/watch.sh (semantic Tier-1.5 trajectory watcher).
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
watch_sh="$root/skills/notify-nt/bin/watch.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

repo="$tmp/demo-repo"
state="$tmp/watch-state"
mkdir -p "$repo/plan"
git -C "$repo" init -q
git -C "$repo" config user.email "test@example.com"
git -C "$repo" config user.name "Test"
printf 'hello\n' >"$repo/README.md"
printf -- '- [x] done item\n- [ ] open item\n' >"$repo/plan/workplan.md"
git -C "$repo" add -A
git -C "$repo" commit -q -m "initial"

transcript="$tmp/transcript.jsonl"
cat >"$transcript" <<'EOF'
{"line": 1, "msg": "starting build"}
{"line": 2, "msg": "error: module foo missing"}
{"line": 3, "msg": "error: module foo missing"}
{"line": 4, "msg": "error: module foo missing"}
EOF

export NT_WATCH_HOME="$state"
export NT_WATCH_SCOPE="demo-repo"

# 1. init
out=$(sh "$watch_sh" init --repo "$repo" --goal "Finish feature X cleanly" --transcript "$transcript")
printf '%s\n' "$out" | grep -q 'initialized scope=demo-repo'

# 2. snapshot detects workplan counts + repeated error THRASH trigger
snap=$(sh "$watch_sh" snapshot)
printf '%s\n' "$snap" | grep -q 'Workplan: done=1 open=1'
printf '%s\n' "$snap" | grep -q 'THRASH(repeated-error)'
printf '%s\n' "$snap" | grep -q 'Finish feature X cleanly'

# 3. steer rejects invalid trigger
if sh "$watch_sh" steer --trigger BOGUS --message "bad" 2>/dev/null; then
  echo "FAIL: invalid trigger should have failed" >&2
  exit 1
fi

# 4. steer accepts valid trigger and read-steer delivers once then clears
sh "$watch_sh" steer --trigger THRASH --message "Stop retrying foo; check import path." >/dev/null
st=$(sh "$watch_sh" status)
printf '%s\n' "$st" | grep -q 'pending_steer=1'

msg1=$(sh "$watch_sh" read-steer)
printf '%s\n' "$msg1" | grep -q 'Stop retrying foo; check import path.'

msg2=$(sh "$watch_sh" read-steer)
printf '%s\n' "$msg2" | grep -q 'no pending steering'

# 5. done retires watch cleanly
done_out=$(sh "$watch_sh" done "all items merged")
printf '%s\n' "$done_out" | grep -q 'retired scope=demo-repo'
st2=$(sh "$watch_sh" status)
printf '%s\n' "$st2" | grep -q 'status=done'

echo "watch: all assertions passed"
