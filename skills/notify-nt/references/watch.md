# notify-nt watch

Mode contract: entry any state, paired with a long-running `/autopilot-nt`, `/lab-nt`, or `/goal` session. Exit: watch session initialized, snapshotted, steered on trigger, or retired. Writes state outside the repo in `$NT_WATCH_HOME/<scope>/` (default `~/.local/state/ntkit/watch`).

A semantic watcher complements `supervise` (which checks liveness and ETA only). An independent read-only agent runs on a 15-minute cadence, inspects the main agent's live trajectory against the goal, and writes guidance **only** when a concrete trigger fires.

## The contract

1. **Read-only observer.** The watcher never edits repository files, runs mutating git commands, or overrides stop-lines.
2. **Evidence first.** Every 15-minute pass runs `sh $SKILL/bin/watch.sh snapshot` to inspect commits since base, working-tree diff, workplan progress, and repeated errors in the live transcript.
3. **Fixed 5-line check:**
   - **Built:** commits and files changed since the last check.
   - **Direction:** on track for the recorded goal, or drifted.
   - **Struggles:** repeated test/tool errors, stalls (`>= 20 min` with no progress), or out-of-scope edits.
   - **Next:** next unblocked step on the workplan.
   - **Action:** `none (healthy)` or one trigger-gated steering note.
4. **Never interrupt a healthy run.** Call `watch.sh steer --trigger <DRIFT|THRASH|STALL|SCOPE> --message '<guidance>'` **only** when a concrete trigger fires. Healthy progress gets zero steering notes.
5. **Main-agent pickup.** The main agent runs `sh $SKILL/bin/watch.sh read-steer` at item or batch boundaries, applies concrete guidance (or logs why it declined), and retires the watch with `watch.sh done '<outcome>'` at run end.

## Commands

- `sh $SKILL/bin/watch.sh init --goal '<text or plan file>' [--repo PATH] [--transcript PATH]`
- `sh $SKILL/bin/watch.sh snapshot`
- `sh $SKILL/bin/watch.sh steer --trigger <DRIFT|THRASH|STALL|SCOPE> --message '<guidance>'`
- `sh $SKILL/bin/watch.sh read-steer`
- `sh $SKILL/bin/watch.sh status`
- `sh $SKILL/bin/watch.sh done '<outcome>'`
