**Mode contract** (`/review-nt win`)

- Invocation: `/review-nt win [area, e.g. "memory" | "page load" | "cost"] [nopr]`
- Entry: a runnable app or service in a git repo, so every claim can be measured. Not in a git repo, or nothing runnable: refuse and say what is missing
- Exit: `plan/win-hunt-<date>.md` holds a baseline table and one ranked row per win, each with before and after numbers, a bad-conditions result and a risk level; OR it holds the baseline and the measured candidates ruled out, titled "no win found"
- Writes: plan/win-hunt-<date>.md; one branch and worktree per win (`win/<slug>`, `.worktrees/win-<slug>`); pull requests, unless `nopr` is given
- Tools: Bash Glob Grep Read Edit Write Agent

A person says someone knowledgeable looked at this app and saw a 10x or larger win hiding in how it runs. `/review-nt win` finds it. No number means no theory: a candidate without a measurement is noted, never built.

## Inputs and defaults

- **Area.** Default: runtime performance of the whole app. If the invocation names something else (memory, cost, bundle size, battery), hunt that instead and say so in Phase 0.
- **`nopr`.** Default: off, so Phase 5 pushes each win branch and opens a pull request. With `nopr`, wins stay as local branches and each pull request description is written into the report. Nothing is ever merged.
- **Hunters.** Default 8 read-only subagents, one per area: startup, rendering, network, database, memory, background work, plus the two areas the stack makes most likely (for example a build step or a cache). Fewer when the app has no such layer; name the ones skipped.

State the area, whether pull requests will open, hunters, scratch data and measurement harness back in one block, then go.

## The run

| Phase | Outcome |
|---|---|
| 1 Baseline | Measure what happens today, before any proposal: for each area one repeatable command, the machine, the number of runs, the median and the spread. Pin the measurement/judge harness with its SHA-256 hash (`shasum -a 256`) and declare the allowed numerical parity tier (`N0` bit-exact, `N1` within baseline seed noise, or `N2` bounded approximate). Use the app's own test or seed data, never real accounts. A path that cannot be measured is listed `not measured` and cannot produce a candidate. |
| 2 Hunt | One hunter per area, in parallel, read-only. Each returns candidates, every one with the measured share of the baseline it controls and the arithmetic for the best case. A theory without a number goes to an `unmeasured notes` list. |
| 3 Pick | Keep the candidates whose measured share could plausibly move the metric 10x or more, then any smaller win that is cheap and low risk. Re-measure each pick yourself before building, because a hunter's number is a claim. |
| 4 Build | Each pick gets its own agent, worktree and branch. Verify the measurement/judge script's SHA-256 matches Phase 1 before accepting any win. The agent measures before and after with the same harness, records its achieved parity tier (`N0`, `N1`, or `N2`), and the existing tests pass; a faster wrong answer or looser-than-allowed parity tier is not a win. It then runs the bad conditions: a huge account (data many times the seed size), a slow network (throttled), an old device (limited CPU and memory), and a dropped connection mid-request. A condition that cannot be made is reported `not exercised`, never skipped silently. |
| 5 Pull requests | Unless `nopr`. Push only the `win/<slug>` branches and open one pull request per win. The description begins with the line `10WH (10x Win Hunt)`, then the before and after table, the bad-conditions table, the risk level and how to revert. One pull request per win. |
| 6 Ranking | After each pull request is made (or each branch finished, with `nopr`), update the running rank in `plan/win-hunt-<date>.md`. |

## The running rank

One row per win: name, branch or pull request, measured factor, **parity** (`N0` bit-exact, `N1` within seed noise, `N2` bounded approximate), **size** (high: 10x or more, medium: 2x to under 10x, low: under 2x), **risk** (high, medium or low), bad-conditions result. Sort by size, largest first, then by risk, lowest first, so the top row is the biggest win that is safest to ship.

- **Low risk:** isolated change, covered by tests, trivial to revert.
- **Medium risk:** touches a shared path or changes behaviour under load.
- **High risk:** changes stored data, concurrency, cache correctness or public behaviour.

End the record with an `## Impact` section saying what should change in `plan/pending.md`, or `- none — <reason>`.

## Stop-lines

- Measure and build on seed or scratch data only. No load test against production, no real account, no real customer data.
- Compare before and after on the same machine, in the same run order, with the same harness. A number from a different setup is not comparable.
- Never merge and never delete a branch. The only outward actions are pushing the `win/<slug>` branches and opening their pull requests, and `nopr` turns both off.
- Teardown: list the worktrees and branches that remain, why, and the command that removes each. Remove only what this run created.
