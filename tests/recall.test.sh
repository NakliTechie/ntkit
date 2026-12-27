#!/bin/sh
# Deterministic test for skills/traces-nt/bin/recall.py (cross-agent FTS5 recall + secret redaction)
set -eu

here=$(cd "$(dirname "$0")" && pwd)
recall="$here/../skills/traces-nt/bin/recall.py"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

mkdir -p "$tmp/claude" "$tmp/codex" "$tmp/agy/conv-1/.system_generated/logs"

cat > "$tmp/claude/sess-a.jsonl" <<'EOF'
{"role":"user","timestamp":"2026-12-27T10:00:00Z","content":"Why did we pick sqlite FTS5 for ntkg instead of Lance?"}
{"role":"assistant","timestamp":"2026-12-27T10:01:00Z","content":"We kept SQLite FTS5 to preserve the 3.6 MB zero-daemon core. Never leak AKIAIOSFODNN7EXAMPLE in logs."}
EOF

cat > "$tmp/codex/sess-b.jsonl" <<'EOF'
{"role":"assistant","timestamp":"2026-12-27T11:00:00Z","content":"Decided to run plans-sync secret gate before git commit."}
EOF

cat > "$tmp/agy/conv-1/.system_generated/logs/transcript.jsonl" <<'EOF'
{"role":"user","timestamp":"2026-12-27T12:00:00Z","content":"Check HorizonKV staggered refresh interval 16 for mflashkv-mac."}
EOF

db="$tmp/recall.sqlite"
out=$(python3 "$recall" --db "$db" index --claude-dir "$tmp/claude" --codex-dir "$tmp/codex" --agy-dir "$tmp/agy")
echo "$out" | grep -q "indexed 3 changed file(s)"

# Re-running index with no changes must skip all 3 files
out2=$(python3 "$recall" --db "$db" index --claude-dir "$tmp/claude" --codex-dir "$tmp/codex" --agy-dir "$tmp/agy")
echo "$out2" | grep -q "indexed 0 changed file(s)"

# Cross-agent search hits claude and redacts AWS key
res=$(python3 "$recall" --db "$db" search "SQLite FTS5" --json)
echo "$res" | grep -q '"agent": "claude"'
echo "$res" | grep -q '\[REDACTED\]'
if echo "$res" | grep -q 'AKIAIOSFODNN7EXAMPLE'; then
  echo "FAIL: secret leaked into recall output" >&2
  exit 1
fi

# Agent filter works for codex and agy
python3 "$recall" --db "$db" search "plans-sync" --agent codex --json | grep -q '"agent": "codex"'
python3 "$recall" --db "$db" search "HorizonKV" --agent agy --json | grep -q '"agent": "agy"'

echo "ok"
