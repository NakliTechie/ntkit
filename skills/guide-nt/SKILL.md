---
name: guide-nt
description: "Regenerate the HTML feature guide from its generator, or boot a seeded demo with explorer."
allowed-tools: Bash Glob Grep Read Edit Write Agent mcp__claude-in-chrome__* mcp__computer-use__* mcp__Claude_Browser__*
metadata:
  argument-hint: "[role/feature to focus | 'update' to refresh an existing guide | demo [seed | explorer | launch | host | probe] [host=<demo-hostname>] [files=<storage-hostname>]]"
  entry: "at least one surface is runnable (dev server, CLI binary, or built .app); guide generator committed (or created this run). demo: app boots with the shared demo seed; hosted demo also needs host=<hostname> in a zone the user named"
  exit: "`guide/regenerate.sh` exits 0 and its `guide/index.html` is committed: `git status --short guide/` prints nothing. demo: live-app and explorer links handed over; hosted: every public hostname refused the anonymous probe first"
  writes: "guide generator + output. demo: demo/ (seed, reset script, explorer), plan/demo-protocol.md (created or updated in place)"
---

Build a **searchable HTML guide** for the app: identify each user role, drive the running app through their features **capturing screenshots or terminal transcripts**, and assemble a single-file `guide/index.html` (role sections × feature subsections × captioned captures, with **inline search**).

`$SKILL` is the directory containing this skill's loaded `SKILL.md`; sibling kit skills sit beside it (`$SKILL/../<skill>/`).

**The guide is a build artifact.** Its source of truth is a small committed **generator**: a capture script (route-plans per role, tagged with a capture backend) plus a builder (captions and sections as data → HTML). Edit the generator and regenerate; never hand-edit `index.html`.

If no surface can be detected (no dev server, no CLI entry point, no app bundle), say so; there is nothing to capture.

Optional input: a role (`admin`) or feature (`checkout`) to scope the capture to, or `update` to refresh an existing guide. If empty, cover every role and their primary features.

**Demo mode — `/guide-nt demo`.** A presenter's launcher: boot the real app seeded and ready, build an interactive explorer of what's been built, and hand over links to both. Without `host=` it runs local-only and publishes nothing; with `host=` it may touch only the zone the user named and must pass an anonymous probe before printing a public link. Read `references/demo.md` and follow it instead of the phases below.

## Guards

- **Seed data only.** Capture with the shared demo seed; never type real credentials or sensitive data into any app, native ones included.
- **computer-use needs a human.** The `native-macos` backend asks the user to grant access per app, so it does not run unattended; say so before starting.
- **Commit, do not push.**

## The run

On entering a phase, read its Detail file first, then act. Do not read ahead.

| Phase | Outcome | Detail |
|---|---|---|
| 1 Surfaces | The app classified as `browser` · `cli` · `native-macos` · `mixed`. The backend decides the route-plan shape and the capture path. | `references/surfaces-and-routes.md` |
| 2 Roles + routes | Roles per surface and an ordered route-plan per role, derived from `verify/features/` when it exists, plus one `HERO_FLOW` of 2–3 captures (entry → key action → result) that `/ship-nt package` films. | `references/surfaces-and-routes.md` |
| 3 Generator | Exists → update its data (route rows, captions, sections) and preserve every hand-written caption. Missing → scaffold `guide/capture.*`, `guide/build_index.py`, `guide/regenerate.sh`. | `references/generator.md` |
| 4 Capture | Every route captured with its backend's readiness wait and blank-capture guard; `update` re-shoots only changed routes. A blank or failing route is a bug for `/review-nt walk`, not something to paper over. | `references/capture.md` |
| 4b Rules (optional) | For a feature that is a process, a small Python model of its states with the product's rules, every reachable state checked by `bin/statecheck.py`, each guard switched off to show what it prevents, and a Rules section in its guide entry. | `references/rules-panel.md` |
| 5 Build | One self-contained, searchable `index.html` themed from the app's own CSS tokens and usable on a phone. A process drawn as a chart follows `references/charts.md`. | `references/build.md` |
| 6 Verify | The served guide checked at desktop and phone width; coverage, capture counts, blind spots and the path printed. Commit the guide; do not push. | `references/verify.md` |
