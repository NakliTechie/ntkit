---
name: decide-nt
description: "Append one dated decision to plan/history.md; `ground` first tests a hard problem's beliefs."
allowed-tools: Bash Read Write Edit
metadata:
  argument-hint: '<short rationale, e.g., "Chose JWT for stateless validation"> | ground "<hard problem>"'
  entry: "any state"
  exit: "`grep -m1 '^- ' plan/history.md` prints `- <today> <decision text>` (Decisions is the first section, newest first)"
  writes: "plan/history.md, plan/assumptions.md (when the decision is a rule); ground: plan/ground-<date>-<slug>.md only"
---

Record a decision in the current project's `plan/history.md`. Input that starts with the word `ground` is the `ground` mode: read `$SKILL/modes/ground.md` and follow it instead of the steps below (`$SKILL` is the directory containing this skill's loaded `SKILL.md`). It tests a hard problem's beliefs and hands back three options; it records nothing until the owner picks. Everything that isn't a decision (ideas, observations, deferrals) stays in the session's own notes and its day summary instead.

1. **Text** — the invocation text verbatim; if empty, ask *"What did you decide?"* and use the reply.
2. **Locate** — not in a git repo → ask which project. create or check `plan/` per [MEMORY.md §0](https://github.com/NakliTechie/ntkit/blob/main/MEMORY.md#0-where-plan-lives): a broken `plan` symlink is a stop; if missing, create it in `$NT_PLAN_STORE` and symlink it in when that is set, else `mkdir plan`; then `git check-ignore -q plan`, else add `/plan` (no trailing slash) to `.gitignore`. If `plan/history.md` is missing, create it with `# History`, `## Decisions`, `## Log`, `## Dead ends`.
3. **Append** at the top of `## Decisions` (newest first): `- YYYY-MM-DD <decision text>`.
4. **Rules go to the register too** ([MEMORY.md §8](https://github.com/NakliTechie/ntkit/blob/main/MEMORY.md#8-assumptions)):
   - The decision constrains later design ("always", "never", "only", "must", "every", "no X") → append an entry to `plan/assumptions.md` (create it with `# Assumptions` if missing): next free `A<n>`, `source: SAID <today> "<the user's words>"`, `goal:`, `scope:`, `status: confirmed <today>`. No reason in the text → ask *"What is this rule for?"* once and use the reply as the goal; an entry without a goal is malformed.
   - The text confirms, narrows or retires an entry (`confirm A4`, `retire A7`, `narrow A4 to computers only`) → flip that entry's `status:` line only (`confirmed <today>`, `retired <today>`, or a new entry for the narrower rule and `narrowed <today> by A<new>` on the old one). The history line records the call.
5. **Confirm**, nothing more:

```
Recorded in plan/history.md:
  - <YYYY-MM-DD> <decision text>
[if a register entry was written:] plan/assumptions.md: A<n> <added | confirmed | narrowed by A<m> | retired>
```

Don't commit, push, or run `/windup-nt`.
