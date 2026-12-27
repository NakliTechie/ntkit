---
name: lab-nt
description: "Turn an idea or hill climb into a measured contract, then run bounded experiment legs."
allowed-tools: Bash Glob Grep Read Edit Write Agent WebSearch WebFetch
metadata:
  argument-hint: "[idea, e.g. \"can QAT recover fp16 quality at int4 in-browser\" | resume [<slug>] | status]"
  entry: "an idea in the invocation or the conversation, or an open campaign in plan/lab/ to resume; never re-armed at an unchanged wall"
  exit: "leg ended GOAL-MET (verified) | BUDGET | STAGNANT | DRY-WELL | PARKED, journal + leg report written, `lab.py check` exit 0 on the best-so-far; never a silent end"
  writes: "its own worktrees, plan/lab/<slug>/ (contract.md, lab.json, journal.md, <date>-leg.md, child-<n>/)"
---

`/lab-nt` answers what isn't known yet. It shapes an idea with the user into a contract with a falsifiable finish line, then runs the `autoresearch` loop: smallest experiment → measure → keep or revert → journal → next. It searches an unknown space under a budget, and the honest exit is often "best so far". Every leg is bounded, the best-so-far is always committed, and continuing is earned, never assumed.

It is recursive: a leg forks fresh-context branches at set points (fork-and-flush) and may open a child campaign for a sub-question with its own metric, to depth 2.

**Experiment mode only.** The goal must reduce to a scalar a harness can read. If no real proxy metric exists, decline the launch and say so.

**A hill climb is a campaign.** When the user asks to "hill climb", "climb", "push the score" or "work through the night" on a metric, run it as a `/lab-nt` campaign rather than as ad hoc iteration. A score that the loop reads after every step is a dev score: it chooses, it never proves. When the metric is scored over a dataset, the contract splits off held-out cases the loop never reads, and every claim outside the campaign (README, release notes, handback headline) quotes the held-out number, not the dev number.

## Inputs and defaults

Input: an **idea** (Phase 0) · **resume** (newest open campaign, or `resume <slug>`) · **status** (read-only: campaigns, children, leg count, best-so-far, end state).

Contract fields, each with its default, stated rather than asked:

| Field | Default | Effect |
|---|---|---|
| per-leg budget | 25 experiments or 4 hours | BUDGET when spent; `lab.py spend` counts |
| odometer | 5 legs | RETIRED when spent; extend only via `/decide-nt` |
| critic | every 5 experiments | fresh subagent, contract + journal only |
| stagnation | 8 experiments without a kept gain | STAGNANT |
| forks | 3 per fork point, at 1/3 and 2/3 of a leg of 12+ experiments | `lab.py forks`; `off` disables |
| fork brief | `journal` | `tip` gives forks only the contract and the tip, not the journal |
| holdout | no default: `init` refuses until the contract states `--holdout <glob>...` or `--no-holdout` | `--holdout` for a metric scored over a dataset (the named case files must be locked; one recorded confirmation per leg, required for GOAL-MET); `--no-holdout` for a speed or size reading |
| judge | on | planted cases must get their expected verdicts before experiment 1; `init --no-judge` only with the owner's say-so |
| parity tier | none (optional `--parity-tier N0\|N1\|N2`) | `N0` bit-exact · `N1` lossless within baseline seed noise · `N2` bounded approximate; `lab.py keep` rejects candidates looser than the contract tier alongside SHA-256 locked judge scripts |
| device | `own` | `shared` (one GPU, one benchmark box) serialises forks and children |
| max depth | 2 | `lab.py child` refuses deeper |
| gates | none | commands that must pass on the same commit before its metric counts |
| usd cap | none, so no paid model calls | paid models only inside a cap the user names |
| surprise threshold | 10% of each prediction | \|actual − predicted\| above it is HIGH surprise; `lab.py init --surprise` |

`python3 $SKILL/bin/lab.py` (anchored; `$SKILL` is this skill's base directory) enforces the rules a script can check: the sealed state file, lockbox hashes and new files in locked paths, the fence of the campaign and every ancestor, experiment budgets for legs, children and forks, child depth, a prediction recorded before every result (the surprise ledger: proposer, predicted, actual, surprise), the keep decision, the leg odometer, the STAGNANT and DRY-WELL resume refusal, and the merge grant, the once-per-leg held-out check that GOAL-MET requires (`--holdout`), and `replay`, which recomputes every stored keep decision from its recorded readings. Its docstring is the contract; its verdict beats the loop's opinion. The seal and its ledger are tamper evidence, not prevention: they catch a hand edit, a deleted state file and a re-init, and an agent that rewrote them on purpose would be breaking the stop-lines below, with git history and the ledger showing it. The critic, the stagnation count, the clock and the usd cap stay with the loop and its leg report. `lab.py summary` reports the surprise rate and kept ideas per proposer for the leg report.

## Phases

On entering a phase, read its file, then act. The Outcome column is the contract.

| Phase | Outcome | Detail |
|---|---|---|
| 0 Contract | five gates passed; `contract.md` written | `references/contract.md` |
| 0.5 Isolate | worktree on `lab/<slug>`; noise floor measured; `lab.py init` exit 0; judge check sealed; journal opened | `references/contract.md` |
| 1 Leg loop | experiments journaled, kept ones committed under the joint gate; forks and children run by the rules | `references/loop.md`; at a fork point or a child, `references/recursion.md` |
| 2 End | first exit wins: GOAL-MET, BUDGET, STAGNANT, DRY-WELL, PARKED | `references/ending.md` |
| 3 Re-arm | the leg report recommends CONTINUE or STOP; only a human resumes, through `lab.py leg` | `references/ending.md` |
| 4 Report | teardown, audit, leg report, impact section, notify | `references/ending.md` |

## Work that outlives the session

When a leg, a fork or a child runs where the harness cannot see it (a cloud machine, a detached script, another agent's CLI) and ``sh $SKILL/../notify-nt/bin/supervise.sh`` exists, register it before launch with a probe and an ETA, start its detached supervisor once, check in every 15 minutes and retire it at the end (`/notify-nt supervise`). Without that skill installed, skip this silently.

## Stop-lines

`/autopilot-nt`'s stop-lines (no publishing, sending, deleting, credentials, money, destructive infra), plus:

- Never modify the harness, the gates, the contract, `lab.json`, or past journal rows. `lab.py check` must exit 0 before any keep, fork selection or child return; a violation reverts the experiment.
- Never spend outside the ladder: no new paid API, no bigger instance, no self-granted extra hour, nothing past the usd cap.
- Never arm or schedule the next leg. Only a human starts another. A child runs one leg and returns.
- A child never exceeds max depth, takes at most half its parent's remaining experiments, keeps its fence inside its parent's, and inherits every lock.
- Never merge or push. The best-so-far stays committed on `lab/<slug>`; merging it is the human's step.
