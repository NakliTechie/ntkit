# Forks and child campaigns

Read this when `$LAB forks` reaches a fork point, or when an experiment exposes a sub-question for a child campaign.

## Fork-and-flush (downward recursion, breadth)

One run of an agent settles into one line of ideas, and more compute on that run does not leave it; forking the workspace with an empty conversation does.

- **When:** at the experiment numbers `$LAB forks <dir>` prints (one third and two thirds of a leg of 12 or more experiments), unless the contract says `forks: off`.
- **Carve:** for each fork, `$LAB fork <dir> <dir>/f<p>-<i> --experiments <e>` (fork point p, fork i). Each fork gets its own sealed state with its share of the budget, so parallel forks never write the same file and none can spend another's experiments. A fork does not fork again.
- **Run:** from the branch tip, create K worktrees `.worktrees/lab-<slug>-f<p>-<i>` on branches `lab/<slug>-f<p>-<i>`. Launch K fresh subagents with no conversation history. Each brief holds only: the contract, the journal, its fork directory, and the loop rules in `references/loop.md`; with the contract's `fork brief: tip`, leave the journal out and give only the contract and the tip; it books with `$LAB spend <its fork dir>`. On `device: shared`, forks run one after another, never in parallel, because parallel runs corrupt each other's measurements.
- **Select:** before re-measuring, predict each fork tip in the parent (`$LAB predict <dir> f<p>-<i> --proposer <the fork's proposer> --predicted <the fork's own best reading>`). Re-measure each fork tip against the current tip with the harness (interleaved on a shared device), run the gates on the leading fork, then `$LAB check <dir> --base <current tip>` in the leading fork's worktree. The best fork that `$LAB keep --id f<p>-<i>` accepts becomes the new tip; if none does, the tip stays. Remove the fork worktrees and branches; their journal rows stay.
- **Flush the coordinator too:** after selection, fold the loop's own context to contract + journal + tip before the next experiment.

## Unmerged branch handoff (chained generations)

When Generation 2 must build on Generation 1's verified recipe before a human merges Generation 1 to the default branch:

1. **Require a verified handoff tip:** Generation 1 leaves its winning commit on a draft branch (or unmerged PR branch) with `lab.py check` exit 0, passing gates, and its leg report recorded. Never hand off an unverified or failing tip.
2. **Branch from the handoff tip:** start Generation 2's worktree from Generation 1's branch tip rather than the default branch, record Generation 1's branch name and tip SHA as the base in Generation 2's `contract.md`, and run `lab.py baseline` on that tip so Generation 2 measures incremental gain on top of Generation 1.
3. **Keep both unmerged for human review:** Generation 2 never merges Generation 1 into the default branch. Both stay as stacked branches until the owner reviews and merges them.

## Child campaigns (downward recursion, depth)

Use a child when an experiment exposes a sub-question with its own scalar metric that a short campaign can settle, such as "the best tile size for this kernel shape" inside "make this kernel faster".

1. **Write** `<dir>/child-<n>/contract.md`: question, metric (read by a locked harness), threshold, fence, budget, and its own noise floor.
2. **Open:** `$LAB child <dir> <dir>/child-<n> --experiments <m> [--fence '<narrower glob>']`. It refuses beyond max depth (default 2), more than half of the parent's remaining experiments, or a fence outside the parent's; the child inherits every parent lock, and its `check` applies the fence of every ancestor.
3. **Run:** one fresh subagent with the child contract, on branch `lab/<slug>/c<n>` from the parent tip, in its own worktree, under these same loop rules. It may open its own child if depth allows. One leg only: `$LAB leg` refuses a child. On `device: shared` the parent waits while the child measures.
4. **Return:** the child records its end with `$LAB end`, writes its leg report in its own directory, and the parent journals one row: `c<n> · question · end state · best metric · SHA`. Merging the child's tip into the parent is then an ordinary parent experiment: predict it (the child's best reading is the prediction), measure with the parent harness, gates, `$LAB check`, keep or revert.
