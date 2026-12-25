<h1 align="center">ntkit</h1>

<p align="center">
  <strong>Give your coding agent 15 skills to remember decisions, audit your project, and check that fixes work.</strong>
</p>

<p align="center">
  The skills are Markdown files. Installing them requires no ntkit account or server.
</p>

<p align="center">
  <a href="../../releases/latest"><img alt="latest release" src="https://img.shields.io/github/v/release/NakliTechie/ntkit?style=flat-square&color=0891b2"></a>
  <a href="LICENSE"><img alt="MIT" src="https://img.shields.io/badge/license-MIT-0891b2?style=flat-square"></a>
  <img alt="install: shell" src="https://img.shields.io/badge/install-shell-0891b2?style=flat-square">
  <img alt="account: none" src="https://img.shields.io/badge/account-none-0891b2?style=flat-square">
</p>

![ntkit workflow map: 15 coding agent skills across five phases, a daily session loop, and the scholia knowledge vault used at every phase](assets/workflow.png)

## Install

Clone ntkit, then run the install command for your agent from the checkout.

```sh
git clone https://github.com/NakliTechie/ntkit && cd ntkit
```

| Agent | Install for your user account |
|---|---|
| Codex | `./install.sh "$HOME/.agents/skills"` |
| Claude Code | `./install.sh --claude "$HOME/.claude/skills"` |
| OpenCode | `./install.sh "${XDG_CONFIG_HOME:-$HOME/.config}/opencode/skills"` |

For another agent that loads [Agent Skills](https://agentskills.io/specification), pass its skills directory to `./install.sh`. The Claude option adds autocomplete hints. To upgrade, `./install.sh --list <dir>` shows which installed skills are the same, differ or are missing, and `./install.sh --update <dir>` installs the checkout, moving differing copies to a dated `.ntkit-replaced-*` folder. Add `--claude` for Claude Code.

Try a project review that changes no code. Open the project in your agent and ask for this skill. It writes its findings, with file locations and a proposed work plan, to `plan/forward-pass-<date>.md`.

```text
Use the review-nt skill in code mode to review this project.
```

You can also type `$review-nt code` in Codex, `/review-nt code` in Claude Code or `@review-nt code` in OpenCode v2. The examples below use Claude’s slash notation. Browser and independent review steps require those capabilities in your agent.

To try ntkit in just one project, pass an absolute path inside that project to the same installer. Use `.agents/skills` for Codex, `.claude/skills` with `--claude` for Claude Code, or `.opencode/skills` for OpenCode.

## Why

When you switch agents or start a new session, you can lose the reason for a decision and the list of unfinished work. ntkit keeps both in your repository. Its review skills can inspect the whole app and name the check that proves a fix works.

## Pick up where you stopped

Each repo keeps a gitignored `plan/` folder with three files: `history.md` (decisions, log, dead ends), `pending.md` (now, parked, open questions) and `workplan.md` (chunked, checkboxed work). Set `NT_PLAN_STORE` to keep every plan in one backed-up folder ([MEMORY.md §0](MEMORY.md#0-where-plan-lives)). `/windup-nt` writes them at the end of a session. `/resume-nt` reads them at the start and names the state.

The `-nt` suffix keeps the skill names distinct from other installed commands.

## Carry your preferences across agents

Every new agent asks again who you are, how you write and how you work. `/prefs-nt init` gathers the answers from the global files your agents already have into one folder of markdown you own. `/prefs-nt sync` writes the global file of each installed agent from that folder: Claude Code, Codex, Gemini CLI, opencode, goose and amp. Agents append what they learn to an inbox that reaches the others at the next sync, and `/prefs-nt fold` sorts it in. `plan/` keeps what one repo knows; this folder keeps what holds in every repo.

## Run it unattended

`/autopilot-nt` works a workplan overnight in its own worktree. It merges a green gate to main and holds a red one on its own branch.

The example uses the Claude Code CLI. Other hosts need their own non-interactive runner and permissions.

```cron
0 2 * * *  cd ~/code/myproject && timeout 6h claude -p "/autopilot-nt" --dangerously-skip-permissions >> ~/.ntkit-cron.log 2>&1
```

`--dangerously-skip-permissions` does what it says, so schedule only commands that carry their own guardrails. The morning report is what `/resume-nt` reads.

`/autopilot-nt fleet` runs `/autopilot-nt` in several repositories at once. It triages which repos can run, writes one constraint brief before launch, relays your answers to each run, and keeps a morning digest. Optional: `hooks/claim-guard.py` is a Claude Code Stop hook that blocks a reply saying "done" or "fixed" when no check ran after the last edit. `install.sh` does not install it; add `python3 -I <checkout>/hooks/claim-guard.py` under `hooks.Stop` in your settings.

## Commands

```
/scaffold-nt            # new project: folder, git, remote, seeded plan/, verification budget
/resume-nt              # start of session: read the handoff, name the state, wait or go
/decide-nt "<why>"      # mid-session: append a dated one-line decision
                        #   ground "<problem>": test a hard problem's beliefs first, get three options
/autopilot-nt           # anytime: work a workplan or goal, unattended, in its own worktree
                        #   fleet <folder>: triage many repos, run autopilot in each, keep a digest
/lab-nt                 # research: shape an idea into a falsifiable contract, run bounded legs
/research-nt "<q>"      # research: a web question into a cited report; drafts the plan, then runs
/notify-nt supervise    # anytime: register work that outlives the session; check in, alert on a stall
/review-nt <mode>       # code: cold whole-app audit, batched fix-workplan (read-only)
                        #   ux: cold first-timer review, ranked onboarding and nav failures (read-only)
                        #   walk [map]: drive each role (browser, CLI, TUI, API), fix bugs, leave a harness
                        #   live: the real deployed runtime, machine evidence (read-only on code)
                        #   harden: map a surface's paths, harden each in rounds
                        #   win [nopr]: hunt a 10x performance win; measure first, one worktree per fix, ranked by size and risk
/tidy-nt                # upkeep: clear what this session created; lists first, deletes by name
                        #   project: find the GB in old weights, worktrees, archives; Trash only on apply
/traces-nt              # upkeep: investigate your agent traces (tracelens); findings with fix targets
/guide-nt               # anytime: walk each role, build a single-file searchable HTML guide
                        #   demo: seeded app and explorer; host=<name> serves it via a tunnel
/ship-nt <mode>         # package: readiness gate, screenshots, launch video, drafted posts (never posts)
                        #   legal: the legal launch-risk screen alone
                        #   release: semver, CHANGELOG, tag, push after you confirm, verify the deploy live
/windup-nt              # end of session: day summary, pending, commit and push, tomorrow's handoff
/replan-nt              # occasionally: fold accumulated files back into the three canonical ones
/notify-nt              # after a run: desktop notification and optional phone push
/prefs-nt               # any agent: one preferences folder, written into every agent's global file
```

The knowledge vault is a separate tool, [scholia](https://github.com/NakliTechie/scholia): `/capture-nt <url|file>` saves a source, `/ask-nt <question>` answers only from the vault, with citations, and `/panel-nt <question>` puts one question to several models and ranks their answers (`--mine` asks which published technique fits a slow spot). `/research-nt`, `/lab-nt` and `/scaffold-nt` check the vault before the web. The review skills (`/review-nt code`, `/review-nt ux`, `/review-nt walk`, `/review-nt harden`) follow the same probe-first rules when they call another model family. Without scholia they search the web and nothing else breaks.

## Verify it yourself

```bash
tests/run.sh
evals/run.sh --dry-run decide-nt-appends-one-line   # preview one model evaluation and its budget
```

The local suite checks the skill files, both install formats, bundled scripts and evaluation fixtures. For model-based checks, the evaluation runner uses Claude Code and requires a separate login. See [the evaluation instructions](AUTHORING.md#11-test-it).

## License

MIT © Chirag Patnaik. Sources, adapted text and their licence notices are listed in [CREDITS](CREDITS.md).

[AUTHORING](AUTHORING.md) · [CREDITS](CREDITS.md) · [STATES](STATES.md) · [ATTEST](ATTEST.md) · [SUBSTANCE](SUBSTANCE.md) · [MEMORY](MEMORY.md) · [DRIVER](DRIVER.md) · [CHANGELOG](CHANGELOG.md) · [github.com/NakliTechie](https://github.com/NakliTechie)
