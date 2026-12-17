---
name: ship-nt
description: "Cut a release (pushes after confirm), or package launch drafts and legal screen; never posts."
allowed-tools: Bash Glob Grep Read Edit Write Agent Skill mcp__claude-in-chrome__*
metadata:
  argument-hint: "<release [major | minor | patch | x.y.z] | package [gate | assets | drafts] | legal>, e.g. \"release minor\" | \"package gate\""
  entry: "a mode named in the invocation or inferred from context; then that mode's own entry, stated in its file's Mode contract (release: gate green, no open fix-workplan, no held autopilot branch; package: shipped or gate-green verifying)"
  exit: "the chosen mode's exit check passes (its Mode contract), or the mode refuses with the guard named"
  writes: "release: CHANGELOG.md, version bump, git tag. package and legal: marketing/ (or the repo's existing card path), plan/launch-drafts.md, plan/launch-caption.txt, plan/launch-video-plan.md; .gitignore (`/plan`, `/marketing` and `/brag-output*` lines only); a missing README, LICENSE or llms.txt only on the user's yes"
---

One command for taking a finished project out the door. Each mode is a full procedure in its own file; read only the chosen mode's file and follow it.

`$SKILL` is the directory containing this skill's loaded `SKILL.md`. Mode files and their `modes/<mode>/references/` paths are relative to it.

## Pick the mode

The first word of the input names the mode; the rest is that mode's input. Empty or unrecognised first word: infer the mode from the request ("cut v2.1" → `release`, "get it ready to announce" → `package`, "any legal risk before launch?" → `legal`). If the request fits more than one, ask once, naming the candidates. State the mode you picked before you start.

| Mode | What it does | Read |
|---|---|---|
| `release` | Semver, CHANGELOG, then, after you confirm, commit, annotated tag, push, GitHub release, and verify the deploy live | `modes/release.md` |
| `package` | Launch readiness gate, marketing screenshots, cards and launch video, drafted social posts | `modes/package.md` |
| `legal` | The legal launch-risk screen alone; reports and stops | `modes/package.md`, run with focus `legal` |

## Stop-lines that hold in every mode

- **`release` publishes only after the user confirms.** It shows the version, the CHANGELOG diff, the notes and the exact commands, then pauses. No answer, no push, no tag. Never force-push.
- **`package` and `legal` draft, never post.** Nothing is posted, published or sent. The one outward action is the repo's own social card, per `modes/package.md`.
- **A red gate stops the run.** `release` refuses an illegal transition to `shipped`; `package` stops at a blocker. The only way past is a logged `/decide-nt` override, and a secret in the tree or history or a tracked `plan/` is never overridable.

Examples: `/ship-nt release minor` · `/ship-nt package gate` · `/ship-nt legal`
