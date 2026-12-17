---
name: tidy-nt
description: "Delete what this session created, by name; `project` proposes a project-wide artifact sweep."
allowed-tools: Bash Glob Grep Read Write
metadata:
  argument-hint: "[list | log <path> <purpose> | project [path | apply <id>]]"
  entry: "any state; run mid-session, after a long run, or before /windup-nt"
  exit: "this session's disposable artifacts deleted by name and reported with size and file count; free space reported. project: a ranked plan/reclaim-<date>.md written; nothing moved without a per-item apply"
  writes: "the session ledger only; deletes only items this session created. project: plan/reclaim-<date>.md; moves to the Trash only on an explicit apply <id>, logged with bytes moved"
---

Clear out what **this session** made. It never touches another project's files, a running app's profile, or a shared cache that predates the session.

Input: empty → inventory, delete the disposable items, report. It does not wait for confirmation. `list` → inventory and propose only, delete nothing. `log <path> <purpose>` → append one ledger line and stop.

**Project mode — `/tidy-nt project`.** A project-wide sweep for orphaned model checkpoints, stale downloads and dead artifacts that `.gitignore` hides from git but not from disk, whoever made them. It is **read-only**: it ranks candidates and writes `plan/reclaim-<date>.md`, and moves nothing without a per-item `/tidy-nt project apply <id>`, then only to the Trash. Read `references/project.md` and follow it instead of the steps below.

## The ledger

A JSONL file at `<scratchpad>/ledger.jsonl` (the session scratchpad directory; if none, `${TMPDIR:-/tmp}/ntkit-ledger-<project>.jsonl`). One line per artifact: `{"path": "...", "bytes": N, "files": N, "purpose": "...", "keep_until": "..."}`. Any step that creates something over 50 MB or 1,000 files appends a line when it creates it: a downloaded model, a copied profile, a build directory, a temp test-data directory, a worktree, a started server.

## Step 1 — Inventory

Collect candidates from four signals and merge them by path:

1. **Ledger lines** with a path that still exists.
2. **Files newer than the session start** in known roots: this session's own scratchpad and any temp directory this session created (never the scratchpad's parent, whose other folders belong to other sessions), the project's git-ignored directories (`git status --ignored --short`), and tool output folders the session ran (`snapshots/`, `renders/`, `.artifacts/`, `tmp/`).
3. **Processes started this session**: preview servers, dev servers, background tasks, launchd agents (`pgrep -fl`, `/tasks`).
4. **Work folders touched by background agents.** Re-list every folder a subagent wrote to after it finishes.

For each candidate record `path`, `bytes`, **file count** (`find <dir> -type f | wc -l`), birth date (`stat -f %SB`), and source signal.

## Step 2 — Classify

- **Mine, disposable** — regenerable output (contact sheets, worker packets, caches this session wrote, rejected samples). Propose deletion.
- **Mine, keep** — a deliverable, source, or input needed to re-run (the final render, narration audio, fonts the project loads). Keep and say why.
- **Not mine** — birth date before the session start, another project's path, another session's folder (of any project), a shared cache another tool owns, anything under a running app's profile. Report with name and size. Never propose deletion.
- **Flood** — over 20,000 files in one directory. Flag it first, whatever its size, and name the script that wrote it when `git log` shows one.

## Step 3 — Delete by name

Print one table: path · size · files · class · why. With no argument, delete every **Mine, disposable** item straight away; do not ask. Leave **Mine, keep**, **Not mine** and **Flood** items alone. With `list`, stop after the table. Deletion rules:

- Delete each confirmed item **by its exact path**. Use `rm` for files this session wrote, `rm -r` for a directory named in the table. Never loop "delete all" over a directory, an origin, a port, a cache folder or an HF folder.
- Stop a server by its PID from the process list, never by name pattern.
- Another project's files, a model checkpoint, and anything git-tracked are never deleted automatically. Name them in the report; they need the user's explicit say-so for that item.

## Step 4 — Report

```
Tidied <project>.
Removed: <N> items, <MB> MB, <files> files — <name · size> for each
Kept: <name · size · why>, …
Not mine, left alone: <name · size · birth date>, …
Stopped: <server/PID> …
Free space: <df -h / Avail>
```

Mark the ledger lines for removed items `removed`. Do not write to `plan/`, do not commit, do not push. If the session made nothing worth removing, say so in one line.
