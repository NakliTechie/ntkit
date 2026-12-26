---
name: notify-nt
description: "Desktop and phone pings; `supervise` watches work outliving the session, alerting when it stalls."
allowed-tools: Bash
metadata:
  argument-hint: "<message> | supervise [register|checkin|status|done] | watch [init|snapshot|steer|read-steer|status|done]"
  entry: "any state"
  exit: "ping attempted on every configured channel, never failing the caller; supervise/watch: state updated or retired"
  writes: "nothing in the repo; supervise keeps state in $NT_SUPERVISE_HOME, watch in $NT_WATCH_HOME"
---

Send a short completion ping to the user: one line, every configured channel, never block, never fail loudly.

**`supervise` mode.** When the first word of the input is `supervise`, read `references/supervise.md` and follow it instead of the steps below. It registers delegated work that outlives the session (a cloud job, a detached script, another model's CLI), checks in on it, and alerts when it stalls or overruns. `$SKILL/bin/supervise.sh` is the tool; other skills call it at that path.

**`watch` mode.** When the first word of the input is `watch`, read `references/watch.md` and follow it instead of the steps below. It manages a read-only 15-minute independent trajectory watcher and trigger-gated steering inbox (`$SKILL/bin/watch.sh`) for long `/autopilot-nt`, `/lab-nt`, or `/goal` runs.

**Phone topic:** `NTFY_TOPIC` names an [ntfy.sh](https://ntfy.sh) topic (unguessable; the topic *is* the auth). Unset → skip the phone push.

## Step 1 — Compose the message

If the input is non-empty, that's the message — use it verbatim. If empty, write one line summarizing what just finished in this session (command · project · outcome), e.g. `myapp: autopilot-nt Batch A done — 5 fixed, 1 deferred`. One line, plain text, no markdown.

## Step 2 — Deliver, best-effort, every configured channel

The message is untrusted text: never paste it inside a command's quotes. Read it once into a variable through a quoted heredoc, then pass only `"$msg"`:

```sh
IFS= read -r msg <<'EOF'
<msg>
EOF
```

- **Desktop** — macOS: `osascript -e 'on run argv' -e 'display notification (item 1 of argv) with title "ntkit"' -e 'end run' "$msg"`. Linux: `notify-send -- "ntkit" "$msg"`. Skip silently if neither exists.
- **Phone** — if `$NTFY_TOPIC` is set: `printf '%s' "$msg" | curl -fsS -m 10 --data-binary @- "https://ntfy.sh/$NTFY_TOPIC"`.

Wrap every delivery so a failure is swallowed (`|| true`).

## Step 3 — Confirm

One line, listing where the ping went: `Pinged: desktop · ntfy (<topic>)` — or `Pinged: nowhere (no channel configured — set NTFY_TOPIC or run on a machine with a desktop)`. Don't write to plan/, commit or push.
