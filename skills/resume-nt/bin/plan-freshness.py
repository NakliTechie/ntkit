#!/usr/bin/env python3
"""Read-only plan/ drift and staleness check for /resume-nt and /windup-nt.

1. Prints a sha256 + mtime fingerprint of plan/pending.md and plan/history.md.
   Pass --check <fingerprint> later in the session to detect external edits
   made by sibling sessions or worktrees (exit 1 on drift, 0 when unchanged).
2. Scans ## Now in plan/pending.md for open items older than --stale-days
   (default 14) that are not marked [x], [paused-by: ...], or [superseded-by: ...].
"""

from __future__ import annotations

import argparse
import datetime as dt
import hashlib
import re
import sys
from pathlib import Path

TRACKED = ("pending.md", "history.md")
HEADING = re.compile(r"^##\s+(?P<name>.+?)\s*$")
# Top-level list item (no leading spaces) in ## Now with a leading YYYY-MM-DD date.
NOW_ITEM = re.compile(
    r"^(?:[-*]|\d+[.)])\s+(?:\[(?P<box>[ x~])\]\s*)?(?P<date>\d{4}-\d{2}-\d{2})\b(?P<rest>.*)$"
)
RESOLVED_TAG = re.compile(r"\[(?:paused-by|superseded-by):", re.IGNORECASE)


def file_stamp(path: Path) -> tuple[str, int | None]:
    if not path.is_file():
        return "missing", None
    raw = path.read_bytes()
    digest = hashlib.sha256(raw).hexdigest()[:12]
    mtime = int(path.stat().st_mtime)
    return digest, mtime


def make_fingerprint(plan_dir: Path) -> str:
    parts = []
    for name in TRACKED:
        digest, mtime = file_stamp(plan_dir / name)
        if mtime is None:
            parts.append(f"{name}=missing")
        else:
            parts.append(f"{name}={digest}@{mtime}")
    return ",".join(parts)


def parse_fingerprint(fp: str) -> dict[str, str]:
    out: dict[str, str] = {}
    for token in fp.split(","):
        token = token.strip()
        if not token or "=" not in token:
            continue
        name, val = token.split("=", 1)
        digest = val.split("@", 1)[0]
        out[name.strip()] = digest.strip()
    return out


def find_stale_now(pending_path: Path, today: dt.date, stale_days: int) -> list[tuple[int, str, str]]:
    if not pending_path.is_file():
        return []
    section = ""
    stale: list[tuple[int, str, str]] = []
    for line in pending_path.read_text(encoding="utf-8", errors="replace").splitlines():
        hm = HEADING.match(line)
        if hm:
            section = hm.group("name").strip().lower()
            continue
        if section != "now":
            continue
        m = NOW_ITEM.match(line)
        if not m:
            continue
        if m.group("box") == "x":
            continue
        rest = m.group("rest")
        if RESOLVED_TAG.search(rest):
            continue
        try:
            item_date = dt.date.fromisoformat(m.group("date"))
        except ValueError:
            continue
        age = (today - item_date).days
        if age > stale_days:
            snippet = re.sub(r"^[\s—–-]+", "", rest).strip()
            if len(snippet) > 90:
                snippet = snippet[:87].rstrip() + "..."
            stale.append((age, m.group("date"), snippet))
    stale.sort(key=lambda r: (-r[0], r[1]))
    return stale


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description="Check plan/ drift and stale Now items (read-only).")
    ap.add_argument("plan_dir", help="Path to the project's plan/ directory")
    ap.add_argument("--stale-days", type=int, default=14, help="Flag Now items older than N days (default 14)")
    ap.add_argument("--today", help="Override today's date as YYYY-MM-DD (for tests)")
    ap.add_argument("--check", metavar="FINGERPRINT", help="Exit 1 if pending.md or history.md changed since FINGERPRINT")
    args = ap.parse_args(argv)

    plan_dir = Path(args.plan_dir)
    if not plan_dir.is_dir():
        print(f"error: plan directory not found: {plan_dir}", file=sys.stderr)
        return 2

    if args.check is not None:
        recorded = parse_fingerprint(args.check)
        if not recorded:
            print("error: invalid --check fingerprint", file=sys.stderr)
            return 2
        changed = []
        for name in TRACKED:
            cur_digest, _ = file_stamp(plan_dir / name)
            old_digest = recorded.get(name, "missing")
            if cur_digest != old_digest:
                changed.append(f"plan/{name} ({old_digest} -> {cur_digest})")
        if changed:
            print("DRIFT: external edit detected — reload before continuing: " + ", ".join(changed))
            print("Current: " + make_fingerprint(plan_dir))
            return 1
        print("OK: plan/ unchanged")
        return 0

    try:
        today = dt.date.fromisoformat(args.today) if args.today else dt.date.today()
    except ValueError:
        print(f"error: invalid --today date: {args.today}", file=sys.stderr)
        return 2

    fp = make_fingerprint(plan_dir)
    print(f"Fingerprint: {fp}")
    stale = find_stale_now(plan_dir / "pending.md", today, args.stale_days)
    print(f"Stale Now (>{args.stale_days}d): {len(stale)}")
    for age, date_str, snippet in stale[:3]:
        print(f"  - {date_str} ({age}d): {snippet}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
