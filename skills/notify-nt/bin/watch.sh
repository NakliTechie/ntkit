#!/bin/sh
# watch.sh — semantic Tier-1.5 trajectory watcher state and trigger-gated steering inbox.
# State lives outside the repo in $NT_WATCH_HOME/<scope>/ (default ~/.local/state/ntkit/watch).
# Never modifies repository files.
set -eu

cmd=${1:-help}
[ $# -gt 0 ] && shift || true

die() { printf 'watch: %s\n' "$*" >&2; exit 2; }

shq() {
  printf "'%s'" "$(printf '%s' "$1" | sed "s/'/'\\\\''/g")"
}

resolve_scope() {
  if [ -n "${NT_WATCH_SCOPE:-}" ]; then
    printf '%s' "$NT_WATCH_SCOPE"
    return
  fi
  top=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
  basename "$top"
}

state_dir() {
  home=${NT_WATCH_HOME:-"$HOME/.local/state/ntkit/watch"}
  scope=$(resolve_scope)
  printf '%s/%s' "$home" "$scope"
}

now_iso() {
  TZ=Asia/Kolkata date '+%Y-%m-%dT%H:%M:%S+05:30'
}

now_epoch() {
  date '+%s'
}

cmd_init() {
  repo=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
  goal=""
  transcript=""
  interval=900
  while [ $# -gt 0 ]; do
    case "$1" in
      --repo) repo=$2; shift 2 ;;
      --goal) goal=$2; shift 2 ;;
      --transcript) transcript=$2; shift 2 ;;
      --interval) interval=$2; shift 2 ;;
      *) die "unknown init flag: $1" ;;
    esac
  done
  [ -n "$goal" ] || die "init requires --goal '<text or path>'"
  dir=$(state_dir)
  mkdir -p "$dir"
  base_sha=$(git -C "$repo" rev-parse HEAD 2>/dev/null || printf 'NONE')
  {
    printf 'REPO=%s\n' "$(shq "$repo")"
    printf 'BASE_SHA=%s\n' "$(shq "$base_sha")"
    printf 'TRANSCRIPT=%s\n' "$(shq "$transcript")"
    printf 'INTERVAL=%s\n' "$(shq "$interval")"
    printf 'STARTED_EPOCH=%s\n' "$(now_epoch)"
    printf 'STARTED_AT=%s\n' "$(shq "$(now_iso)")"
    printf 'LAST_PROGRESS_EPOCH=%s\n' "$(now_epoch)"
    printf 'STATUS=active\n'
  } >"$dir/meta.env"
  if [ -f "$goal" ]; then
    cp "$goal" "$dir/goal.md"
  else
    printf '%s\n' "$goal" >"$dir/goal.md"
  fi
  : >"$dir/steer-inbox.md"
  : >"$dir/steer-acked.md"
  : >"$dir/checks.log"
  printf 'watch: initialized scope=%s base=%s dir=%s\n' "$(resolve_scope)" "$base_sha" "$dir"
}

cmd_snapshot() {
  dir=$(state_dir)
  [ -f "$dir/meta.env" ] || die "no active watch in $dir (run init first)"
  # shellcheck disable=SC1090
  . "$dir/meta.env"

  now_e=$(now_epoch)
  elapsed_min=$(( (now_e - STARTED_EPOCH) / 60 ))

  commits=""
  diff_stat=""
  dirty=""
  if [ "$BASE_SHA" != "NONE" ] && git -C "$REPO" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    commits=$(git -C "$REPO" log --oneline "${BASE_SHA}..HEAD" 2>/dev/null || true)
    diff_stat=$(git -C "$REPO" diff --stat 2>/dev/null || true)
    dirty=$(git -C "$REPO" status --short 2>/dev/null || true)
  fi

  workplan_open=0
  workplan_done=0
  if [ -f "$REPO/plan/workplan.md" ]; then
    workplan_open=$(grep -c '^[[:space:]]*- \[ \]' "$REPO/plan/workplan.md" 2>/dev/null || true)
    workplan_done=$(grep -c '^[[:space:]]*- \[x\]' "$REPO/plan/workplan.md" 2>/dev/null || true)
  fi

  # Detect repeated error signatures (>= 3 occurrences in last 120 lines of transcript; normalize digits/timestamps)
  repeated_err=""
  if [ -n "$TRANSCRIPT" ] && [ -f "$TRANSCRIPT" ]; then
    repeated_err=$(tail -n 120 "$TRANSCRIPT" \
      | grep -i -E 'error|failed|exception|traceback|exit code [1-9]' 2>/dev/null \
      | sed 's/[0-9][0-9]*/#/g' \
      | sort | uniq -c | sort -rn \
      | awk '$1 >= 3 {print; exit}' || true)
  fi

  # Track progress timestamp whenever commits or dirty files change
  sig=$(printf '%s|%s' "$commits" "$dirty" | cksum | awk '{print $1}')
  prev_sig=""
  [ -f "$dir/last.sig" ] && prev_sig=$(cat "$dir/last.sig")
  if [ "$sig" != "$prev_sig" ]; then
    printf '%s' "$sig" >"$dir/last.sig"
    LAST_PROGRESS_EPOCH=$now_e
    tmp="$dir/meta.env.tmp"
    grep -v '^LAST_PROGRESS_EPOCH=' "$dir/meta.env" >"$tmp"
    printf 'LAST_PROGRESS_EPOCH=%s\n' "$LAST_PROGRESS_EPOCH" >>"$tmp"
    mv "$tmp" "$dir/meta.env"
  fi
  stale_min=$(( (now_e - LAST_PROGRESS_EPOCH) / 60 ))

  triggers=""
  [ "$stale_min" -ge 20 ] && triggers="${triggers}STALL(${stale_min}m) "
  [ -n "$repeated_err" ] && triggers="${triggers}THRASH(repeated-error) "
  [ -z "$triggers" ] && triggers="NONE"

  printf '%s | elapsed=%sm | stale=%sm | triggers=%s\n' "$(now_iso)" "$elapsed_min" "$stale_min" "$triggers" >>"$dir/checks.log"

  printf '=== WATCH SNAPSHOT (%s) ===\n' "$(now_iso)"
  printf 'Scope: %s | Elapsed: %sm | Stale: %sm | Triggers: %s\n' "$(resolve_scope)" "$elapsed_min" "$stale_min" "$triggers"
  printf 'Workplan: done=%s open=%s\n' "$workplan_done" "$workplan_open"
  printf '\n--- Goal ---\n'
  cat "$dir/goal.md"
  printf '\n--- Commits since %s ---\n' "$BASE_SHA"
  if [ -n "$commits" ]; then printf '%s\n' "$commits"; else printf '(none)\n'; fi
  printf '\n--- Working tree ---\n'
  if [ -n "$dirty" ]; then printf '%s\n' "$dirty"; else printf '(clean)\n'; fi
  if [ -n "$diff_stat" ]; then
    printf '\n--- Diff stat ---\n%s\n' "$diff_stat"
  fi
  if [ -n "$repeated_err" ]; then
    printf '\n--- Repeated error (>=3 in tail) ---\n%s\n' "$repeated_err"
  fi
}

cmd_steer() {
  dir=$(state_dir)
  [ -f "$dir/meta.env" ] || die "no active watch in $dir"
  trigger=""
  message=""
  while [ $# -gt 0 ]; do
    case "$1" in
      --trigger) trigger=$2; shift 2 ;;
      --message) message=$2; shift 2 ;;
      *) die "unknown steer flag: $1" ;;
    esac
  done
  case "$trigger" in
    DRIFT|THRASH|STALL|SCOPE) ;;
    *) die "steer requires --trigger one of DRIFT | THRASH | STALL | SCOPE" ;;
  esac
  [ -n "$message" ] || die "steer requires --message '<guidance>'"

  ts=$(now_iso)
  printf -- '- [%s] **%s**: %s\n' "$ts" "$trigger" "$message" >>"$dir/steer-inbox.md"
  printf 'watch: queued %s steering note\n' "$trigger"
}

cmd_read_steer() {
  dir=$(state_dir)
  [ -f "$dir/steer-inbox.md" ] || { printf 'watch: no pending steering\n'; return 0; }
  if [ ! -s "$dir/steer-inbox.md" ]; then
    printf 'watch: no pending steering\n'
    return 0
  fi
  cat "$dir/steer-inbox.md"
  {
    printf '# Acknowledged at %s\n' "$(now_iso)"
    cat "$dir/steer-inbox.md"
  } >>"$dir/steer-acked.md"
  : >"$dir/steer-inbox.md"
}

cmd_status() {
  dir=$(state_dir)
  [ -f "$dir/meta.env" ] || { printf 'watch: inactive\n'; return 0; }
  # shellcheck disable=SC1090
  . "$dir/meta.env"
  pending=0
  [ -f "$dir/steer-inbox.md" ] && pending=$(grep -c '^- \[' "$dir/steer-inbox.md" 2>/dev/null || true)
  checks=0
  [ -f "$dir/checks.log" ] && checks=$(wc -l <"$dir/checks.log" | tr -d ' ')
  printf 'watch: scope=%s status=%s checks=%s pending_steer=%s\n' "$(resolve_scope)" "$STATUS" "$checks" "$pending"
}

cmd_done() {
  dir=$(state_dir)
  [ -f "$dir/meta.env" ] || { printf 'watch: inactive\n'; return 0; }
  outcome=${1:-"completed"}
  tmp="$dir/meta.env.tmp"
  grep -v '^STATUS=' "$dir/meta.env" >"$tmp"
  printf 'STATUS=done\nENDED_AT=%s\nOUTCOME=%s\n' "$(shq "$(now_iso)")" "$(shq "$outcome")" >>"$tmp"
  mv "$tmp" "$dir/meta.env"
  printf 'watch: retired scope=%s (%s)\n' "$(resolve_scope)" "$outcome"
}

case "$cmd" in
  init) cmd_init "$@" ;;
  snapshot) cmd_snapshot "$@" ;;
  steer) cmd_steer "$@" ;;
  read-steer) cmd_read_steer "$@" ;;
  status) cmd_status "$@" ;;
  done) cmd_done "$@" ;;
  help|-h|--help)
    cat <<'EOF'
Usage: watch.sh <command> [args]
  init --goal '<text|file>' [--repo PATH] [--transcript PATH] [--interval SEC]
  snapshot
  steer --trigger <DRIFT|THRASH|STALL|SCOPE> --message '<guidance>'
  read-steer
  status
  done ['<outcome>']
EOF
    ;;
  *) die "unknown command: $cmd" ;;
esac
