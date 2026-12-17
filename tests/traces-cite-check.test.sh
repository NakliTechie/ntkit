#!/bin/sh
# traces-nt cite_check.py against a synthetic tracelens archive: a clean findings file, an Antigravity
# pointer, a missing
# file, a line past the end, a finding with no pointer, a bad fix-target type, a missing Measure
# line, an empty file, a missing archive, a pointer that leaves the archive, a missing findings
# file, and --home without a value. No model calls.
set -eu
command -v python3 >/dev/null || { echo "python3 not found"; exit 77; }
CC=$(cd "$(dirname "$0")/.." && pwd)/skills/traces-nt/bin/cite_check.py
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
bad=0
expect() { # expect <description> <exit code> <substring> <findings file> [extra args]
  desc=$1; want_rc=$2; want=$3; file=$4; shift 4
  set +e; out=$(TRACELENS_HOME="$work/home" python3 "$CC" "$file" "$@" 2>&1); rc=$?; set -e
  if [ "$rc" -ne "$want_rc" ]; then
    echo "FAIL $desc: exit $rc, wanted $want_rc"; printf '%s\n' "$out" | sed 's/^/     | /'; bad=1; return
  fi
  case $out in *"$want"*) : ;; *)
    echo "FAIL $desc: output lacks '$want'"; printf '%s\n' "$out" | sed 's/^/     | /'; bad=1 ;;
  esac
}

mkdir -p "$work/home/archive/claude/-tmp-x" "$work/home/archive/codex/2026/01/05" "$work/home/archive/antigravity/antigravity-cli"
seq 1 30 | sed 's/^/{"n":&}/' >"$work/home/archive/claude/-tmp-x/s1.jsonl"
seq 1 10 | sed 's/^/{"n":&}/' >"$work/home/archive/codex/2026/01/05/r1.jsonl"
seq 1 5 | sed 's/^/{"n":&}/' >"$work/home/archive/antigravity/antigravity-cli/a1.jsonl"

finding() { # finding <n> <evidence> <fix type> [measure]
  printf '## F%s — cause\n- Signal: approval_stall · rows: 3 · sessions: 2 · weeks: a..b\n- Evidence: %s\n- Cause (inferred): x\n- Fix target: %s — rule\n- Proposed change: y\n%s- Status: proposed\n\n' \
    "$1" "$2" "$3" "${4-- Measure: signal = 'approval_stall' — expect 3/week → 0/week
}"
}

{ echo '# Trace findings — 2026-01-05'; echo 'Scope: all'; echo
  finding 1 '`claude/-tmp-x/s1.jsonl:30`, `codex/2026/01/05/r1.jsonl:1`' agent-instructions
  finding 2 '`claude/-tmp-x/s1.jsonl:1`' claude-md; } >"$work/clean.md"
expect "clean file passes" 0 "2 findings, 3 citations, 0 failures" "$work/clean.md"

{ finding 1 '`antigravity/antigravity-cli/a1.jsonl:5`' agent-instructions; } >"$work/ag.md"
expect "Antigravity pointer resolves" 0 "1 findings, 1 citations, 0 failures" "$work/ag.md"

{ finding 1 '`claude/-tmp-x/nope.jsonl:3`' skill; } >"$work/missing.md"
expect "missing archive file fails" 1 "file not in archive" "$work/missing.md"

{ finding 1 '`codex/2026/01/05/r1.jsonl:11`' skill; } >"$work/past.md"
expect "line past the end fails" 1 "line past the end (10 lines)" "$work/past.md"

{ finding 1 '`claude/-tmp-x/s1.jsonl:2`' skill; finding 2 'none given' skill; } >"$work/nocite.md"
expect "finding with no pointer fails" 1 "F2: no evidence pointer" "$work/nocite.md"

{ finding 1 '`claude/-tmp-x/s1.jsonl:2`' settings; } >"$work/badtype.md"
expect "unknown fix-target type fails" 1 "fix target 'settings' not in" "$work/badtype.md"

{ finding 1 '`claude/-tmp-x/s1.jsonl:2`' skill ''; } >"$work/nomeasure.md"
expect "missing Measure line fails" 1 "F1: no 'Measure:' line" "$work/nomeasure.md"

echo '# Trace findings — empty' >"$work/empty.md"
expect "file with no findings fails" 1 "no '## F<n>' findings" "$work/empty.md"

expect "missing archive is a usage error" 2 "no archive at" "$work/clean.md" --home "$work/nowhere"

echo '{"n":1}' >"$work/home/outside.jsonl"
{ finding 1 '`claude/../../outside.jsonl:1`' skill; } >"$work/escape.md"
expect "pointer leaving the archive fails" 1 "path leaves the archive" "$work/escape.md"
ln -s "$work/home/outside.jsonl" "$work/home/archive/claude/link.jsonl"
{ finding 1 '`claude/link.jsonl:1`' skill; } >"$work/symlink.md"
expect "symlink leaving the archive fails" 1 "path leaves the archive" "$work/symlink.md"

expect "missing findings file is a usage error" 2 "no findings file at" "$work/absent.md"
expect "--home without a value is a usage error" 2 "Usage:" "$work/clean.md" --home

# installed layout: skills copied side by side, outside the repo (the shared resolver loads from there)
mkdir -p "$work/installed"; cp -R "${CC%/traces-nt/bin/cite_check.py}/traces-nt" "${CC%/traces-nt/bin/cite_check.py}/review-nt" "$work/installed/"
CC=$work/installed/traces-nt/bin/cite_check.py
expect "installed copy passes a clean file" 0 "2 findings, 3 citations, 0 failures" "$work/clean.md"

[ "$bad" -eq 0 ] && echo "all cite_check cases pass"
exit "$bad"
