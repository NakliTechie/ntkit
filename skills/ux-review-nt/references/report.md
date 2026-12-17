## Phase 5 — Rank, propose the ideal journey, and report

### Rank

- **Stable IDs** `C/H/M/L` (the `/forward-pass-nt` scheme), ranked by how badly each blocks a newcomer reaching first value. The Phase 4 objective audit is its own track, labelled score or checklist.
- **Each finding:** the step or screen · what a cold user experiences · why it trips them · a concrete fix · tagged **quick win** (a label, a default, a dead button) or **structural** (reorder onboarding, regroup nav → `/decide-nt`). Flail findings are marked as such and carry the beat index they replay from.
- **The counter-proposal:** a re-ordered ideal first-run sequence and a re-grouped IA, concrete and step by step.

### Write `plan/ux-review-YYYY-MM-DD.md`

Per ATTEST, in this order:

1. **Header**: date, scope, surface (Phase 0), the cold-start state used, the newcomer persona walked, the **armed invariant set**, and the `Reviewer:` line.
2. **The newcomer journey**: the Phase 2 narrative, friction flagged inline, timestamps into the recording.
3. **Findings**: ranked `C/H/M/L`, each tied to a beat, with fix and tag, marked scripted walk or flail.
4. **The flail**: budget spent (interactions and minutes), yield, or the skip reason.
4a. **Friction stack**: every step the journey made the newcomer take that is not their own work: a sign-in, pairing, code, approval, permission prompt, key, licence or confirm. One numbered line each, with its beat. Only now, after the walk, read `plan/assumptions.md` if it exists ([MEMORY.md §9](https://github.com/NakliTechie/ntkit/blob/main/MEMORY.md#9-assumptions)) and tag each step with the entry id that requires it. A step no entry requires is a finding (`M` by default: friction no rule asks for). A step that rests on a `provisional` entry is marked, so the owner sees friction built on an unconfirmed rule. Append one dated `cost:` line per tagged step to that entry in `plan/assumptions.md` (an append §9 allows any agent); do not route it through `## Impact`.
5. **IA map + proposed re-grouping**: current tree vs the task-grouped version.
6. **Ideal first-run sequence**.
7. **Objective audit**: Lighthouse scores and top failing audits, the native a11y result, or the CLI/TUI checklist, labelled score or checklist.
8. **Coverage / blind spots**: what couldn't be reached cold.
9. **`## Workplan`**: the ranked findings as a fix-workplan, the same shape as `/forward-pass-nt`'s. Themed batches, the keystone first and marked `## Batch A — <theme>  (keystone)`; each item `- [ ] **H2** <fix> (<location>). <one-line why>.`, where the location is the beat and screen, or `path:line` when known. Structural items end `→ /decide-nt`; bugs and invariant breaches end `→ /walkthrough-nt`. `/release-nt` and `/autopilot-nt` read the open `[ ]` items.

Create or check `plan/` as `/decide-nt` step 2 does ([MEMORY.md §0](https://github.com/NakliTechie/ntkit/blob/main/MEMORY.md#0-where-plan-lives)); a broken `plan` symlink stops the run. If today's report exists, suffix `-2`.

### Hand back the recording

Send each recording from `plan/ux-review-<date>-run/` using the host’s file attachment tool, one per viewport. Name a file over 25 MB by its path instead. Without file attachment support (a subagent, a non-interactive run), print the absolute path of the run directory and name each video file. Say whether each is a real recording, an asciicast, or a screenshot contact sheet.

### Media lifecycle

The recordings and screenshots are working evidence, not the record; the report is the record. Keep them while findings are open: the fixer replays beats from them. Once the fixes land and the gates pass, `/windup-nt`'s media sweep deletes the run directory's media by name (or do it then yourself: delete each path `sh $SKILL/../windup-nt/bin/review-media.sh --list <run-dir>` prints), report each deletion with its size, and keep the report, the beat logs and the JSON. Video stays out of a synced plan store (`*.webm` and `*.mp4` ignored there).

**Print to chat:** the worst friction beats, the ranked findings, the flail's yield, the audit results, and the headline of the ideal sequence. Point structural items at `/decide-nt` and bugs and invariant breaches at `/walkthrough-nt`; `/replan-nt` folds the report into `pending.md`/`workplan.md`.
