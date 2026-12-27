---
name: review-nt
description: "Audit code, UX, slop, tests/CI, or live apps; walk roles, harden surfaces, hunt wins."
allowed-tools: Bash Glob Grep Read Edit Write Agent SendUserFile mcp__computer-use__* mcp__Claude_Code_iOS_Simulator__* mcp__Claude_Browser__* mcp__claude-in-chrome__* mcp__plugin_chrome-devtools-mcp_chrome-devtools__*
metadata:
  argument-hint: "<code | ux | walk [map] | live | harden | win [nopr] | slop | tests-ci> [mode input], e.g. \"code src/api\" | \"slop --report-only\" | \"tests-ci --stacked\""
  entry: "a mode named in the invocation or inferred from context; then that mode's own entry, stated in its file's Mode contract"
  exit: "the chosen mode's exit check passes (its Mode contract), or the mode refuses with the guard named"
  writes: "code: plan/forward-pass-<date>.md. ux: plan/ux-review-<date>.md and its -run/ folder. walk: code, the verification harness and feature map, plan/walkthrough-<date>.md (map: plan/walkthrough-map-<date>.md). live: plan/live-check-<date>.md. harden: code, plan/harden-<date>.md, verify/neuter-matrix.md rows, status flips on existing workplan items. win: code on win/<slug> branches in their own worktrees, plan/win-hunt-<date>.md; pull requests unless nopr. slop: plan/slop-audit-<date>.md, slop/<slug> branches/PRs unless --report-only or nopr. tests-ci: plan/tests-ci-audit-<date>.md, tests-ci/<slug> branches/PRs unless --report-only or nopr"
---

One command for the eight ways ntkit reviews an app. Each mode is a full procedure in its own file; read only the chosen mode's file and follow it.

`$SKILL` is the directory containing this skill's loaded `SKILL.md`. Mode files and their `modes/<mode>/references/` and `modes/<mode>/bin/` paths are relative to it.

## Pick the mode

The first word of the input names the mode; the rest is that mode's input. Empty or unrecognised first word: infer the mode from the request ("audit the code" → `code`, "first-run experience" → `ux`, "walk the app as each role" → `walk`, "check the deploy" → `live`, "harden the API" → `harden`, "a friend says there is a 10x win in here" → `win`, "clean up AI slop and dead code" → `slop`, "speed up CI and purge fluff tests" → `tests-ci`). If the request fits more than one, ask once, naming the candidates. State the mode you picked before you start.

| Mode | What it does | Posture | Read |
|---|---|---|---|
| `code` | Cold whole-codebase audit: bugs, security, stray code, stubs, test value, agent-readiness; ranked fix-workplan | Read-only on code; `code fix` then starts `/autopilot-nt` (see below) | `modes/code.md` |
| `ux` | Cold first-run UX walk on a browser, CLI, TUI or native app; ranked report | Read-only on code; cold | `modes/ux.md` |
| `walk` | Walk the running app per role, fixing logical errors inline; `walk map` rechecks the feature map | Edits code, commits locally, never pushes | `modes/walk.md` |
| `live` | Replay a flow on the real deployed surface for machine evidence | Read-only on code | `modes/live.md` |
| `harden` | Map an agent-facing surface's paths and harden each with independent multi-model agents | Edits code, commits locally | `modes/harden.md` |
| `win` | Hunt a 10x or larger performance win: measure first, build each fix in its own worktree, rank the wins by size and risk | Edits code on branches, commits locally; opens pull requests unless `nopr` | `modes/win.md` |
| `slop` | Hunt dead code, single-use wrappers, ticket-numbered names, diff comments, and silent fallbacks; cross-model reviewed cleanup | Edits code on `slop/<slug>` branches; stacked PRs unless `--report-only` or `nopr` | `modes/slop.md` |
| `tests-ci` | Purge fluff/mock-only tests, group ticket-numbered tests by behavior, and speed up CI without losing real coverage | Edits tests/CI on `tests-ci/<slug>` branches; stacked PRs unless `--report-only` or `nopr` | `modes/tests-ci.md` |

## Stop-lines that hold in every mode

- **Read-only means read-only.** `code`, `ux` and `live` (and `slop`/`tests-ci` with `--report-only`) never edit the project's code, even for a crash they find. A defect hands off to `walk`, `/autopilot-nt` or `/decide-nt`.
- **`ux` stays cold.** It never reads prior findings, earlier review reports or `plan/assumptions.md`, at any phase, because they would contaminate the newcomer posture it manufactures.
- **No real-world side effects.** No mode sends real mail or messages, charges or pays, deletes real data, publishes, or drives a real customer's identity. Stub it, use a scratch tenant, or stop at the step before and report it `not exercised`.
- **Nothing is pushed by a review mode.** `walk`, `harden`, `win`, `slop` and `tests-ci` commit locally; `/windup-nt` ships. The exceptions are `win`, `slop` and `tests-ci`, which push only their own `<mode>/<slug>` branches and open pull requests unless the invocation says `nopr` or `--report-only` (they never merge), and a handoff, not a mode: `code fix` writes the report first, then, only after the user confirms the keystone batch, starts `/autopilot-nt` on it as a separate run under autopilot's own rules (worktree, its own verification, merge and push on green). Without that confirmation, `code fix` stops at the report.

Report file names are fixed by mode (`plan/forward-pass-<date>.md`, `plan/ux-review-<date>.md`, `plan/walkthrough-<date>.md`, `plan/live-check-<date>.md`, `plan/harden-<date>.md`, `plan/win-hunt-<date>.md`, `plan/slop-audit-<date>.md`, `plan/tests-ci-audit-<date>.md`), because `/ship-nt release`, `/autopilot-nt` and plancheck read them by name.

Examples: `/review-nt code security` · `/review-nt ux first-run web` · `/review-nt walk admin` · `/review-nt walk map` · `/review-nt live voice-clone` · `/review-nt harden "the public API"` · `/review-nt win memory` · `/review-nt slop --report-only` · `/review-nt tests-ci --stacked`
