# Mode: ground

Work a problem from checked facts before anyone decides. The mode finds which beliefs the plan rests on, tests the one that matters most, and hands the owner three options. It never picks for the owner and never edits code.

**Mode contract**
- **entry:** any state, and a problem in one or two sentences. Empty input: ask *"What is the problem?"* once.
- **exit:** the gate answered "usual answer" and stopped with no file, or `plan/ground-<date>-<slug>.md` exists with the eight headings below and ends in `## Impact`. `plan/history.md` is unchanged until the owner picks.
- **writes:** `plan/ground-<date>-<slug>.md` only (`<slug>` is three or four words of the problem). The decision line and any register entry come from the owner's pick, through the normal `/decide-nt` steps.

## Gate

Dig only when at least one of these holds: the problem is stuck (the usual answers failed), the decision is large and hard to undo, or everyone does it one way and nobody can say why. Otherwise say *"Everyday problem: the usual answer works"*, give that answer in two sentences, write no file, and stop. Digging is slow; copying is right for most small decisions.

## Steps

1. **Goal.** One sentence that names no solution ("a hole in the wall", not "a drill"). A goal that contains the planned solution is rewritten before going on.
2. **Beliefs.** List every belief the plan rests on, one per line, including what the question takes for granted. Give each a class:
   - **checked**: you observed the thing itself in this session, with a pointer (ran the command, measured the number, read the code or config that does it, or opened the document that is the primary source for that very claim, such as the contract for a contract term).
   - **reported**: a person, an earlier session, or a document that describes the thing (a note, a standup, a README) said so; name which. Re-run or re-read the thing itself to move it up to checked.
   - **assumed**: nobody checked it. "Everyone does it", "it has always been done this way" and anything the wording of the problem takes for granted are assumed.

   Only **checked** is a fact. A belief only the owner can confirm (their goals, limits, numbers) goes into one batched question, not several.
3. **Break the load-bearing assumptions.** Take at most three assumed or reported beliefs that would change the choice if false. Ask of each: how do I know it, where did it come from, who gains if I believe it, what would prove it wrong, what would I do if it were not true. For a problem that keeps recurring, ask why until the cause is something that can be changed directly. For a limit that is "just how it is done", find who set it and whether the reason still applies. Check what can be checked in minutes (read the file, run the command) and reclassify it.
4. **Parts and minimum.** Split the problem into parts and price each in time, money or effort, because the costliest part is often not the expected one. State the smallest version that still meets the goal, and the gap between it and the current plan.
5. **Three options from checked facts.** Each option names the beliefs it needs. Compare with how others do it only after the three exist.
6. **The belief the pick depends on most.** Design the cheapest test that could prove it wrong. Run it now when it is read-only or runs in a scratch directory in minutes; otherwise propose it in `## Impact` (a `/lab-nt` contract when it needs more than one leg).

Write in plain words. A step that needs jargon to explain is not broken down far enough yet.

## The record

`plan/ground-<date>-<slug>.md`, in this order: `## Goal`, `## Beliefs` (a table: belief, class, pointer), `## What fell` (assumptions that turned out wrong or unsupported, and what replaced them; `none` is allowed), `## Parts and minimum`, `## Options` (three, with trade-offs), `## Pick` (a recommendation with the reason, marked as a recommendation), `## Test` (the belief, the test, its result or "not run: <reason>"), `## Impact` (one line per change implied for `pending.md`, `workplan.md` or `history.md`, or `- none — <reason>`).

Then reply with the goal, what fell, the three options in one line each, the recommendation and the test, and ask which option the owner picks. When they answer, record it through the normal `/decide-nt` steps with the record's path in the decision text. An assumption that becomes a standing rule goes to the register per MEMORY.md §8, `INFERRED`, until the owner confirms it.

## Stop-lines

- **A belief is checked only with a pointer.** Without one it stays reported or assumed, however sure it feels.
- **The mode recommends, the owner decides.** No history line, register entry or code change is written before the owner picks.
- **No side effects in the test.** A test that sends, charges, deletes or publishes is proposed in `## Impact`, never run.
