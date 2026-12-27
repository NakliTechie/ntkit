#!/usr/bin/env python3
"""recall.py — Cross-agent session transcript indexer & read-only recall (Claude, Codex, AGY).

Stdlib Python + SQLite FTS5. Incrementally indexes past agent transcripts by
(path, mtime, size) and returns bounded, secret-redacted excerpts citing exact
agent, session file, and line number so /resume-nt and /windup-nt can recover
un-logged rationale and dead ends.

Usage:
  recall.py index [--db PATH] [--claude-dir DIR] [--codex-dir DIR] [--agy-dir DIR]
  recall.py search <query...> [--agent claude|codex|agy] [--limit 8] [--db PATH] [--json]
"""

import argparse
import json
import os
import re
import sqlite3
import sys
from pathlib import Path

DEFAULT_DB = Path(os.environ.get(
    "NTKIT_RECALL_DB", Path.home() / ".cache" / "ntkit" / "recall.sqlite"
))

SECRET_PATTERNS = [
    re.compile(r"\bAKIA[0-9A-Z]{16}\b"),
    re.compile(r"\bgh[pousr]_[A-Za-z0-9]{36,}\b"),
    re.compile(r"\bsk-(?:proj-|ant-)?[A-Za-z0-9_-]{24,}\b"),
    re.compile(r"\bxox[baprs]-[A-Za-z0-9-]{12,}\b"),
    re.compile(r"\bAIza[0-9A-Za-z_-]{35}\b"),
    re.compile(r"-----BEGIN (?:RSA |EC |OPENSSH |PGP )?PRIVATE KEY-----"),
]


def redact(text: str) -> str:
    out = text
    for pat in SECRET_PATTERNS:
        out = pat.sub("[REDACTED]", out)
    return out


def open_db(db_path: Path) -> sqlite3.Connection:
    db_path.parent.mkdir(parents=True, exist_ok=True)
    conn = sqlite3.connect(str(db_path))
    conn.execute("PRAGMA journal_mode=WAL")
    conn.executescript(
        """
        CREATE TABLE IF NOT EXISTS files (
            path TEXT PRIMARY KEY,
            agent TEXT NOT NULL,
            mtime REAL NOT NULL,
            size INTEGER NOT NULL
        );
        CREATE TABLE IF NOT EXISTS turns (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            path TEXT NOT NULL,
            agent TEXT NOT NULL,
            session_id TEXT NOT NULL,
            line_no INTEGER NOT NULL,
            role TEXT NOT NULL,
            ts TEXT NOT NULL,
            body TEXT NOT NULL
        );
        CREATE VIRTUAL TABLE IF NOT EXISTS turns_fts USING fts5(
            body, content='turns', content_rowid='id', tokenize='porter unicode61'
        );
        CREATE TRIGGER IF NOT EXISTS turns_ai AFTER INSERT ON turns BEGIN
            INSERT INTO turns_fts(rowid, body) VALUES (new.id, new.body);
        END;
        CREATE TRIGGER IF NOT EXISTS turns_ad AFTER DELETE ON turns BEGIN
            INSERT INTO turns_fts(turns_fts, rowid, body) VALUES ('delete', old.id, old.body);
        END;
        """
    )
    return conn


def extract_text_from_content(content) -> str:
    if isinstance(content, str):
        return content
    if isinstance(content, list):
        parts = []
        for item in content:
            if isinstance(item, str):
                parts.append(item)
            elif isinstance(item, dict):
                t = item.get("text") or item.get("content") or item.get("output") or ""
                if isinstance(t, str) and t.strip():
                    parts.append(t)
        return "\n".join(parts)
    if isinstance(content, dict):
        t = content.get("text") or content.get("content") or ""
        return t if isinstance(t, str) else ""
    return ""


def parse_jsonl_line(raw: str) -> tuple[str, str, str] | None:
    try:
        obj = json.loads(raw)
    except json.JSONDecodeError:
        return None
    if not isinstance(obj, dict):
        return None
    ts = str(obj.get("timestamp") or obj.get("ts") or obj.get("created_at") or "")
    # Claude Code / Codex / AGY common shapes
    role = str(obj.get("role") or obj.get("type") or "")
    msg = obj.get("message")
    if isinstance(msg, dict):
        role = str(msg.get("role") or role)
        text = extract_text_from_content(msg.get("content"))
    else:
        payload = obj.get("payload")
        if isinstance(payload, dict):
            role = str(payload.get("role") or payload.get("type") or role)
            text = extract_text_from_content(payload.get("content") or payload.get("message") or payload.get("text"))
        else:
            text = extract_text_from_content(obj.get("content") or obj.get("text") or obj.get("prompt"))
    text = text.strip()
    if not text or len(text) < 4:
        return None
    if role not in ("user", "assistant", "human", "model", "response_item", "event_msg", "message"):
        # Still index if it has substantive text under a known role-like string
        if not role:
            role = "turn"
    return role[:24], ts[:32], redact(text[:4000])


def discover_files(claude_dir: Path | None, codex_dir: Path | None, agy_dir: Path | None) -> list[tuple[str, Path]]:
    found: list[tuple[str, Path]] = []
    if claude_dir and claude_dir.is_dir():
        for p in claude_dir.rglob("*.jsonl"):
            if p.is_file():
                found.append(("claude", p))
    if codex_dir and codex_dir.is_dir():
        for p in codex_dir.rglob("*.jsonl"):
            if p.is_file():
                found.append(("codex", p))
    if agy_dir and agy_dir.is_dir():
        for p in agy_dir.glob("*/.system_generated/logs/transcript.jsonl"):
            if p.is_file():
                found.append(("agy", p))
        for p in agy_dir.glob("*.jsonl"):
            if p.is_file():
                found.append(("agy", p))
    return found


def index_transcripts(conn: sqlite3.Connection, roots: list[tuple[str, Path]]) -> tuple[int, int, int]:
    changed_files = 0
    added_turns = 0
    for agent, path in roots:
        st = path.stat()
        pstr = str(path)
        row = conn.execute("SELECT mtime, size FROM files WHERE path=?", (pstr,)).fetchone()
        if row and abs(row[0] - st.st_mtime) < 1e-6 and row[1] == st.st_size:
            continue
        conn.execute("DELETE FROM turns WHERE path=?", (pstr,))
        session_id = path.parent.parent.parent.name if path.name == "transcript.jsonl" else path.stem
        batch = []
        with path.open("r", encoding="utf-8", errors="replace") as fh:
            for idx, line in enumerate(fh, start=1):
                parsed = parse_jsonl_line(line)
                if parsed:
                    role, ts, body = parsed
                    batch.append((pstr, agent, session_id, idx, role, ts, body))
        if batch:
            conn.executemany(
                "INSERT INTO turns(path, agent, session_id, line_no, role, ts, body) VALUES (?,?,?,?,?,?,?)",
                batch,
            )
            added_turns += len(batch)
        conn.execute(
            "INSERT OR REPLACE INTO files(path, agent, mtime, size) VALUES (?,?,?,?)",
            (pstr, agent, st.st_mtime, st.st_size),
        )
        changed_files += 1
    conn.commit()
    total_files = conn.execute("SELECT COUNT(*) FROM files").fetchone()[0]
    return changed_files, added_turns, total_files


def fts_expr(query: str) -> str:
    tokens = re.findall(r"[A-Za-z0-9_.-]+", query)
    if not tokens:
        return ""
    return " AND ".join(f'"{t}"' for t in tokens)


def search_transcripts(conn: sqlite3.Connection, query: str, agent: str | None, limit: int) -> list[dict]:
    expr = fts_expr(query)
    if not expr:
        return []
    where = "WHERE turns_fts MATCH ?"
    params: list = [expr]
    if agent:
        where += " AND t.agent = ?"
        params.append(agent)
    params.append(limit)
    rows = conn.execute(
        f"""
        SELECT t.agent, t.session_id, t.path, t.line_no, t.role, t.ts,
               snippet(turns_fts, 0, '[', ']', ' ... ', 32) AS snip,
               bm25(turns_fts) AS score
        FROM turns_fts
        JOIN turns t ON t.id = turns_fts.rowid
        {where}
        ORDER BY score
        LIMIT ?
        """,
        params,
    ).fetchall()
    return [
        {
            "agent": r[0],
            "session_id": r[1],
            "path": r[2],
            "line_no": r[3],
            "role": r[4],
            "ts": r[5],
            "excerpt": redact(r[6])[:300],
            "score": round(-float(r[7]), 4),
        }
        for r in rows
    ]


def main() -> int:
    p = argparse.ArgumentParser(prog="recall.py")
    p.add_argument("--db", type=Path, default=DEFAULT_DB)
    sub = p.add_subparsers(dest="cmd", required=True)

    ix = sub.add_parser("index", help="incrementally index Claude, Codex, and AGY transcripts")
    ix.add_argument("--claude-dir", type=Path, default=Path.home() / ".claude" / "projects")
    ix.add_argument("--codex-dir", type=Path, default=Path.home() / ".codex" / "sessions")
    ix.add_argument("--agy-dir", type=Path, default=Path.home() / ".gemini" / "antigravity" / "brain")

    sr = sub.add_parser("search", help="search indexed transcripts across agents")
    sr.add_argument("query", nargs="+")
    sr.add_argument("--agent", choices=("claude", "codex", "agy"))
    sr.add_argument("--limit", type=int, default=8)
    sr.add_argument("--json", action="store_true", dest="as_json")

    args = p.parse_args()
    conn = open_db(args.db)

    if args.cmd == "index":
        roots = discover_files(args.claude_dir, args.codex_dir, args.agy_dir)
        changed, turns, total = index_transcripts(conn, roots)
        print(f"indexed {changed} changed file(s), {turns} turn(s) (total {total} file(s))")
        return 0

    q = " ".join(args.query)
    hits = search_transcripts(conn, q, args.agent, args.limit)
    if args.as_json:
        print(json.dumps(hits, indent=2))
        return 0
    if not hits:
        print(f"no matches for: {q}")
        return 0
    for h in hits:
        print(f"[{h['agent']}] {h['path']}:{h['line_no']} ({h['role']} {h['ts']})")
        print(f"  {h['excerpt']}\n")
    return 0


if __name__ == "__main__":
    sys.exit(main())
