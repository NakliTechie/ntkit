# Credits

ntkit borrows rules, methods and wording from the sources below. Skill text carries the rules only; the credits live here (AUTHORING §10).

## Adapted wording, with licence notices

These are adapted from their sources' text, so their licences apply to those passages.

| Source | Licence | Where in ntkit |
|---|---|---|
| [google/mantis](https://github.com/google/mantis) (`mantis-history`, `mantis-review`, `mantis-researcher`, `mantis-calibrate`, variant hunting, `neuter_matrix.py`) | Apache-2.0 | `review-nt code` lenses (history seed, security habits), ranking (caps, challenge before ranking); `review-nt harden` verify round and neuter matrix |
| [OpenQodex](https://github.com/openqodex/openqodex) | Apache-2.0 | `review-nt code` diff-review method and scanner list |
| [cloudflare/security-audit-skill](https://github.com/cloudflare/security-audit-skill) | MIT | `review-nt code` severity anchor and "Not Security findings"; `review-nt live` header checklist |
| [mattpocock/skills](https://github.com/mattpocock/skills) (`improve-codebase-architecture`, `codebase-design`, `DEEPENING.md`) | MIT | `review-nt code` churn, structure tests, recorded-decision rule, test dependency categories |
| [LongCat-DeepResearch](https://github.com/meituan-longcat/LongCat-DeepResearch), © 2026 LongCat (Meituan) | MIT; full text in `skills/research-nt/references/LICENSE-longcat` | `research-nt` prompts |
| [openclaw](https://github.com/openclaw/openclaw) `test-audit` skill | not stated | `review-nt code` test-value lens (paraphrased) |
| [brag](https://github.com/latent-spaces/brag) by Shunit Haviv Hakimi | MIT; installed separately, not bundled | `ship-nt package` launch video |
| [disktree](https://github.com/tobi/disktree) by Tobias Lütke | MIT | `tidy-nt project` scanner (a fork) |
| [pi-workflows](https://github.com/osolmaz/pi-workflows) | — | the skill authoring standard |

Apache-2.0 notice: portions of `skills/review-nt/modes/code*` and `skills/review-nt/modes/harden*` are adapted from google/mantis and OpenQodex, licensed under the Apache License, Version 2.0 (https://www.apache.org/licenses/LICENSE-2.0). The adapted passages were condensed and reworded.

## Ideas only (no text copied)

| Source | Idea used in |
|---|---|
| [labarba/sciwrite](https://github.com/labarba/sciwrite) (Lorena Barba; after Kristin Sainani's *Writing in the Sciences*), skill text CC BY 4.0 | `ATTEST.md` §0.3: a cap on findings per list, caveats apart from findings, no bare "This" |
| [altryne/vstack](https://github.com/altryne/vstack) `my-cracked-friend` (no licence stated; three sentences, none copied) | `review-nt win`: a friend saw a 10x win; find it |
| SWE-sweep, Lieret et al. 2026 ([paper](https://swesweep.com/paper)) | `review-nt code`: hunt bugs by the repo's own contracts |
| [jnsahaj/skills](https://github.com/jnsahaj/skills) `zero-tech-debt` | `review-nt code`: one rule, one owner; structure tests; `autopilot-nt` loop |
| Cursor `pstack` ([`model-the-domain`, `no-comments`](https://github.com/cursor/plugins/tree/main/pstack)) | `review-nt code`: parallel state; comments as symptoms |
| Harel, "Statecharts: A Visual Formalism for Complex Systems" (1987); "make impossible states impossible" | `review-nt code`: implicit state machine inventory and re-entry check |
| Argus, Mang et al., SIGMOD 2026 ([arXiv:2510.06663](https://arxiv.org/abs/2510.06663)) | `review-nt code`: running a check beats judging it |
| Bombadil's zero-spec browser defaults | `review-nt walk`: floor invariants |
| Fork-and-Flush ([arXiv:2610.07447](https://arxiv.org/abs/2610.07447)) | `lab-nt`: forks with an empty conversation |
| TreeOPSD independent replication ([arXiv:2610.23181](https://arxiv.org/abs/2610.23181)) | `lab-nt` and `research-nt`: the simple-fix control |
| raea's quality floor; SenseNova Code2Video `code-video` skill | `ship-nt package`: `check-video.py` loudness, peak and file checks |
| Thorsten Ball, "How I work with Agents" | diagnostic batches test two to four hypotheses; `evals/run.sh --without` |
| MiniMax Code team, `independent-review` and `harness-experiment` skills | the three-input review brief; A/B eval report fields |
| TandemLLM conductor | `SUBSTANCE.md` §6.18–20 run guards |
| TokenEconomizer (arXiv:2610.22732) | `traces-nt` spend ranking |
| Google `elephant-goldfish-model` | `AUTHORING.md` §7: a review that did not run is not clean; contest a finding only with evidence |
| Google Agent Mesh agent skill | `install.sh --list` and `--update` |
| Anthropic, "The components of agent memory" (2026-11-06) | `MEMORY.md` W6; `prefs-nt` size budget |
| Tinycharts and `statechart-art` (April Zhu; `kevintngo/statechart-art`, MIT) | `guide-nt` rules panel and chart rubric; the panel uses a Python checker in place of TLA+ and TLC |
| Thermite (`iammrduncan/thermite`, Apache-2.0); Tan et al., "Scaling Discovery Requires Forgetting" (arXiv:2610.20563) | `lab-nt` judge check, re-measured HIGH-surprise wins, saved reverts, interleaving and per-leg noise floor, fork brief setting |
| AREX-2 (BAAI, arXiv:2609.38288) | `lab-nt` leg diagnosis and round handoff |
| Mainplane; REMORY (arXiv:2610.11287) | `windup-nt` and `resume-nt` "Pick up here" block |
| birep, "LLM UI Smells" (public gist, no licence stated; ideas restated, no text copied) | `review-nt ux`: generated-interface smells |
| `@TheMarshmalon`, "Why Your AI Agent Degrades The Longer You Use It" (Dec 2026) | `resume-nt`, `windup-nt`, `replan-nt`: mid-session `plan/` drift check, explicit pause/supersede/contradict check, 14-day `Now` staleness nudge |
| `justrach/firelang` (ideas only, no licence stated, no code copied) | `lab-nt`: unmerged branch handoff between generations (`recursion.md`); offline clue-retention scoring for fixed-budget build-log truncation (`contract.md`) |
| `sorrycc/skills` `first-principles` (public repo, no licence stated; ideas restated, no text copied); BookNote, "How to use First Principles Thinking" (Dec 2026) | `decide-nt ground`: fact against assumption by what was checked this session, the five questions, three options from facts, one test before committing |
| `shantanugoel` `do-audit` skill (Dec 2026; ideas restated, no text copied) | `review-nt slop` and `review-nt tests-ci`: AI slop / fluff-test / CI targets, two-point cross-provider `--reviewer`, implicit stacked PRs, `--report-only`, and computed-only before/after metrics |
| `DAGroup-PKU/ResearchBoost-Agent` (Apache-2.0, Dec 2026; ideas restated, no text copied) | `lab-nt` and `review-nt win`: `N0`/`N1`/`N2` numerical parity tiers (`N0` bit-exact, `N1` within baseline seed noise, `N2` bounded approximate) enforced alongside SHA-256 frozen judge verification |
