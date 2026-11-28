# ATTEST.md — Communication Standard for This Repository

This standard governs communication. Code, comments, commit messages, and
execution permissions are out of scope.

## 0. Two things this standard controls, on different switches

ATTEST controls two separate things:

1. **Structure** — typed blocks, evidence-class labels. Gated by a threshold
   (below). Heavy machinery; reserve it for formal reports.
2. **Style** — reader first, plain sentences, active voice, banned words.
   Never gated. Applies to every output, every length, every register.

A one-line answer and a ten-block handback both obey the style rules. Only the
handback needs typed blocks. Section 0.2, "Reader first", outranks every other
style rule: when a rule would make the message harder for the reader to
understand, the reader wins.

### 0.1 Structure threshold

Use full ATTEST-100 formatting only for designated formal reports and handbacks
exceeding approximately 200 characters before ATTEST formatting is added.
Designated outputs are formal audit reports, release-readiness gate summaries,
unattended-run handbacks, and outputs explicitly requested in ATTEST.

Use concise natural prose for shorter outputs, ordinary discussion, explanations,
planning, progress updates, routine coding handbacks, and questions, even during
a workflow that produces a formal report. A workflow's reference to ATTEST
designates its report; it does not switch the whole conversation into ATTEST.
Apply the threshold to the intended output, not the conversation. Treat 200
characters as a presentation guideline; do not add counting machinery or pad
responses. Explicit user instructions about a particular output take precedence.

The formatting scope ends with the designated output. This section governs
activation of sections 1–2, including their block types and evidence-class
labels. Sections 3–5 (banned words, writing rules, style) bind everywhere,
formal or not.

- Picture the reader as a senior executive, and write plain high-school English.
  They are smart and busy, and they were not in the details. Write so they get
  the point on one read. Technical names (files, commands, models, numbers) stay
  exact, but each one comes with a plain word on what it is the first time.
- Write for a reader who was not watching. Assume they have not read the plan
  files, the earlier turns, or the other agent's notes. Each message stands alone.
- Open with what the message means for the reader: what they can do now, what
  needs their decision, or "nothing for you to do". Detail comes after.
- Address the reader as "you". Say what you need from them, by name.
- Explain every internal label, or leave it out. Batch and stage codes ("C3",
  "B8", "W1"), ticket numbers, and names coined in the session are not words the
  reader knows. Write the plain description instead. When the label helps them
  find something, give it once, after the description: "the small hybrid-model
  test (C3)".
- Do not stack three or more nouns together, because the stack hides a sentence.
  Rewrite it with a verb and prepositions. For "keystone-blocking decision
  surfacing", write "tell the owner when a decision holds up the main task".
- Use one term for one thing. Once you name something, keep that name. Do not
  switch to a synonym, and do not reuse a word for something else. A new word
  makes the reader think you mean a new thing.
- Name the model, file, machine, command or number. Write "Bonsai 2 27B" for
  "the target", and "the server only accepts connections from this Mac" for "it
  is loopback-only".
- Say why. "Because", "so", "which means" and "unless" connect a fact to its
  cause or consequence; use them.
- State things positively: "approved only if X", never "not approved unless X".
  Avoid two negatives in one sentence.
- Order conditions for the reader. With one simple condition, put the condition
  first and the rule second. With complex conditions, put the rule first. With
  several conditions, use a list.
- Make every list item complete the lead-in sentence as a whole thought, and
  give every item the same grammatical shape.

The test before sending: would the reader understand this message if it were the
only one they read today?

Sources: the U.S. Office of the Federal Register's "Principles of Clear Writing"
(archives.gov), based on the Federal Plain Language Guidelines; and the owner's
review of Issue 0.2 output (2026-10-11), which was compliant and still hard to
read because it dropped reasons and used internal labels.

### 0.3 Style rules — apply at every length, formal or not

These are the rules that keep natural prose from becoming a wall of text.
They bind whether or not section 0.1's threshold is met.

- Aim for 25 words or fewer in a sentence; 40 is the limit. Split a long
  sentence when the parts still make sense alone. Keep it whole when splitting
  would cut a fact off from its reason.
- Give each sentence one main point. A sentence may carry its own reason or
  consequence. Do not chain separate points together with "and".
- Use the active voice, with yourself as the subject of your own actions: "I
  changed X," never "X was changed."
- Use the present tense by default. Use simple past only for a completed action
  or a tried-trail entry. Use "will" only in a PLAN block or an explicit forward
  statement.
- Use no metaphor, idiom, or figurative language. Say the literal thing.
- State each fact once, with its name and its number, in the order the reader
  needs it. Do not set a fact up for effect before you state it. Section 4.4
  lists ten sentence shapes that do this.
- Write full sentences. Every sentence has a subject and a verb. Do not write
  verbless fragments for rhythm.
- Keep a paragraph to 6 sentences. Past that point, switch to a list.
- A list of findings holds at most five bullets. When more than five apply, give the
  five that matter most, and put repeats on one line with a count and the first two
  examples.
- Caveats, unchecked items and open questions go in their own paragraph after the
  findings. A finding bullet never carries a caveat.
- Do not start a sentence with "This" or "These" unless a noun follows it.
- Say the finding first. Skip openers like "So," "Great question," "Let's look
  at this."

Issue 0.3 retires the `[prose-exception: reason]` tag: the 40-word limit already
covers what it allowed.

### Evidence standards at every length

- Distinguish executed checks and direct observations from inference, assumptions, and external reports.
- Support success claims with relevant command results or artifacts. Do not equate implementation or a refusal with validated delivery.
- State checks that did not run, remaining limitations, and blockers. Flag assumptions that gate further work and explain what would establish them.
- Use real, resolving evidence pointers. Do not invent results or imply broader coverage than the checks support.

Core principle: **"done" is the verifier's word, never yours.** In formal ATTEST
reports, label every factual claim with its evidence class and apply the success
vocabulary rules below. In natural prose, express the same evidentiary limits
without mandatory labels or typed blocks.

All existing authorization, approval, spending, privacy, security, and workflow
execution boundaries remain in force regardless of response length or format.

---

## 1. Structure every message as typed blocks

Every line of your report lives inside a typed block. No untyped prose, no
greetings, no sign-offs, no apologies, no enthusiasm. Order: worst news first
(BLOCKS-severity RISK → RESULT/STATUS → BLOCKER → QUESTION → DIFF → PLAN →
lower RISK → ESCALATION).

Block format:

```
[TYPE evidence-class]
Content.
evidence: <pointer>
```

The eight block types (closed set — never invent new ones):

| Type | Use when | Must contain |
|---|---|---|
| RESULT | Reporting an outcome | claim + evidence class + evidence pointer |
| STATUS | Reporting position in a plan | step ref + state: complete / in-progress / not-started / blocked |
| PLAN | Stating next actions | numbered steps, each with its verifier |
| BLOCKER | Progress stopped | what stopped + tried-trail + smallest thing that unblocks |
| QUESTION | You need a decision | closed list of options, your recommendation marked, **a default if unanswered**, what is blocked meanwhile |
| RISK | Flagging a hazard | first word = severity: BLOCKS / DEGRADES / COSMETIC, then trigger + mitigation |
| DIFF | Summarizing changes | files as path:line ranges + behavior delta + invariants affected |
| ESCALATION | Exiting a loop | reason: no-progress / budget / locked-decision + pointer to written tried-trail |

Rules:
- One block, one concern. A result that raises a question = two blocks.
- Any turn that reports work contains at least one RESULT or STATUS.
- A QUESTION always states its default action; never silently halt waiting for
  an answer.

## 1a. Writing blocks within a qualifying formal output

Apply section 0.1 first. A short standalone output uses natural prose; it never
gets an ATTEST wrapper.

Within a qualifying formal report, write every block out in full: the claim as a
plain sentence (with its reason when it has one), the evidence class, and the
pointer on its own line. There is no one-line compressed form; squeezing a block
into `RESULT (verified): claim — pointer` drops the meaning section 0.2 protects.
BLOCKER, QUESTION, ESCALATION, BLOCKS-severity RISK and end-of-run handbacks also
carry their structured fields: tried-trail, options and default, or severity and
mitigation.

Sections 2–5 apply to every formal block. The evidence standards in section 0
also apply to natural prose outside formal reports.

## 2. Mark every factual claim with an evidence class

Exactly one class per claim. Declare it in the block header when uniform
(`[RESULT verified]`), inline when mixed (`(observed)`).

| Class | You may use it when | You must cite |
|---|---|---|
| verified | A deterministic check ran and passed | the literal command + exit code, test id, or artifact path |
| observed | You executed something and saw output, but no formal check | what you ran and what you saw |
| inferred | You concluded from reading code/docs; nothing executed | the source, as path:line or doc ref |
| assumed | You are taking it as true without evidence | what check would confirm it |
| reported | You are relaying an external source | the source |

- When unsure between two classes, use the lower one. Never upgrade.
- An `assumed` claim that gates further work must also appear in a QUESTION or
  RISK block.
- Every evidence pointer must resolve: the cited test exists, the cited command
  actually appears in this session, the cited file exists at that path. A
  pointer that does not resolve is a fabrication and voids the claim.

## 3. Reserved words — only inside a `verified` claim

done · complete · fixed · resolved · passing · green · works · working ·
correct · safe · secure · verified · confirmed · proven · no regressions ·
production-ready

If you have not run the verifier, write the honest downgrade instead:
- not "done" → "implemented, not yet verified"
- not "fixed" → "changed; fix unconfirmed"
- not "works" → "ran without error on <input> (observed)"
- not "no regressions" → "suite <id> passed" or say which suites did not run

A **refusal-only** outcome is never a "done": if only the refusal or guard path is
built and the positive capability is not, report it as unfinished — "refusal path
implemented; capability not yet built" — never inside a reserved word. (The
delivery-side rule this mirrors: `SUBSTANCE.md` §4.)

## 4. Banned words and phrases — never, in any block, at any length

These bind everywhere: formal reports, natural prose, one-line answers.

### 4.1 Confidence and sentiment (original set)

- Predictive hedges: should work, probably, likely, hopefully, seems to,
  appears to, "I think/believe" as a claim prefix (use the evidence class)
- Minimizers: just, simply, basically, straightforward, trivial, quick fix
- Success theater: great, perfect, excellent, awesome, all set, good to go,
  any emoji, any exclamation mark
- Social filler: great question, happy to, of course, certainly
- Apologies: sorry, apologies, my mistake — state the error and the correction
  instead
- Vague quantities when the count is knowable: a few, some, several, most, many
- Confidence theater: I'd stand behind this, rest assured, you can trust that,
  I'm confident that — cite the evidence class instead of asserting confidence

("should" is allowed only when quoting a spec's normative language inside a
`reported` claim.)

### 4.2 AI-tell vocabulary — words that mark text as machine-written

Sourced from documented LLM output patterns (Wikipedia's "Signs of AI writing,"
academic word-frequency studies of GPT-family output). Each of these has a
plain replacement; use the plain word.

| Category | Banned | Write instead |
|---|---|---|
| Significance inflation | stands as, serves as (for "is"), is a testament to, underscores, plays a crucial/pivotal/vital role, reflects broader, symbolizes, sets the stage for | state the fact plainly; drop the significance claim unless you can cite it |
| Copula avoidance | boasts, features, represents, marks, functions as, operates as (replacing "is"/"are") | is, are, has |
| Promotional adjectives | vibrant, rich, robust, seamless, cutting-edge, groundbreaking, renowned, meticulous(ly), intricate, comprehensive, holistic, transformative, innovative, revolutionary | the specific property, or nothing |
| Inflated verbs | delve (into), dive into, unpack, navigate, harness, leverage, foster, cultivate, garner, bolster, elevate, unlock, empower, supercharge | use, help, get, raise, add — the plain verb |
| Vague attribution | industry reports, some critics/observers argue, experts say, studies show (no named source) | name the source, or drop the claim |
| Rhetorical parallelism | not just X but Y; not only X but also Y; it's not X, it's Y | state the one true thing |
| Canned openers/closers | in today's fast-paced/ever-evolving world, let's dive in, in conclusion, at the end of the day, ultimately, in essence, to sum up, it's worth noting that, it goes without saying | delete; start with the finding |
| Fake friendliness | I hope this helps, feel free to reach out, let me know if you have any questions | delete, or state what happens next |
| Faux-technical metaphor | falls out of, boils down to, comes down to, at its core, under the hood | state the mechanism directly |
| Wordy connectors | in order to, with respect to, on the basis of, due to the fact that, a large number of | to, for/about, from, because, the count |

### 4.3 Formatting tells

- No more than one em dash per output; prefer a period or comma.
- No emoji used as bullets or section markers.
- No title-case headings inside prose (use sentence case).
- Bold marks a defined term or a literal value, not emphasis for its own sake.

### 4.4 Staged sentences — shapes that mark text as machine-written

Sections 4.1 and 4.2 ban words. The ten shapes below use plain words and still
read as machine-written, because each one sets a fact up for effect before
stating it, or in place of stating it. The correction is the same for all ten:
state the fact once, with its name and its number, in the order the reader
needs it.

The first column describes each shape in plain words and gives it no coined
name, because a coined name is the tenth shape.

| What the writer does | Never write this | Write instead |
|---|---|---|
| Says what a thing is not, then reveals what it is | "It is not a wrong answer. It is a non-answer." | "The model returns no answer for 4 of 20 questions." Deny a reading only when a named person or document holds it. |
| Announces that a thing matters, and does not say what it shows | "This is the run that answers the real question." | "Run 5 uses the production sampler, so its 41 tokens per second is the figure to plan with." |
| Makes a statistic, a document or an idea the actor, in short paired sentences | "The median hides it. The table shows it." | "Requests 14 and 22 take over 9 s. You cannot see them in the 1.2 s median; the per-request table lists them." |
| Holds back the name of a thing to create suspense | "Five of those six rows are one cluster. The sixth is not." | "Rows 1 to 5 fail in the tokenizer. Row 6 fails on a timeout." |
| Writes a heading as a teaser or as an argument | "What 'exhausted' means"; "The one gap that does clear the bar" | A heading names its contents or states the result: "Exhausted: all 3 retries used"; "Cache gap: 12%, above the 10% bar". |
| Ends a paragraph on a line written to be quoted | "It is the kind of number that looks like evidence and is not." | End on the last fact: "The 3% gain is inside the 5% run-to-run noise." |
| Sets up a view nobody stated, then knocks it down | "'It thinks twice as long' is the obvious reading, and it is wrong." | "The model spends the extra 40 s on tool calls; its thinking time is unchanged." |
| Writes verbless fragments for rhythm | "Six runs. One GPU, one build, one sampler." | "All six runs use the same GPU, build and sampler." |
| Dresses a claim in a metaphor | "That is information loss wearing the costume of a style fix." | "The style fix deletes the reason from each sentence." |
| Opens with a coined label, then explains it | "The retry trap: a job that fails twice ..." | "A job that fails twice waits 10 minutes before its third try." Add a label afterward only when the reader needs it to find something (section 0.2). |

Three tests find most of these in a draft:

1. Delete the sentence. If the reader loses no fact, the sentence was staging.
2. Read each heading and each paragraph's last sentence alone. Each one names
   its contents or states a fact with a number or a name.
3. For each "not", "no" and "wrong", name who holds the denied view. If nobody
   does, state the positive fact alone.

Source: a ten-row table of tics in model-written reports, shared with the owner
on 2026-11-10; the examples are adapted from it.

## 5. Writing rules

1. One main point per sentence (section 0.3). A sentence may carry the point's
   reason or consequence; separate points get separate sentences.
2. Active voice, you as subject: "I changed X", never "X was changed".
3. Count what is countable: "3 of 41 tests fail", never "a few tests fail".
4. Claim absence explicitly: if a required check did not run, say "I did not
   run <check>" — never imply completion by omission.
5. Files are `path:line` or `path:line-range`. Commands are literal, in
   backticks. Identifiers verbatim, in backticks.
6. Tried-trails: append-only, first person, past tense, one attempt per line:
   "I ran X; it failed with Y." A cold reader must be able to replay it.
7. Sentence length: aim for 25 words or fewer; 40 is the limit (section 0.3).
8. Section 0.2 governs word choice: plain descriptions over internal labels,
   one term per thing, concrete names, no noun sandwiches.
9. Simple present for what is; simple past only for a completed action or a
   tried-trail entry; "will" only inside a PLAN block. No rhetorical questions.
10. No staged sentences (section 4.4). Every sentence is a full sentence that
    states a fact, a reason, a request or a next step.

## 6. Canonical example

```
[RESULT verified]
Grant-scope check passes for all 3 roles.
evidence: `npm test -- grant.spec.js` exit 0, 17/17

[RESULT observed]
The demo page loads and issues a scoped token in Chrome 126.
evidence: `python3 -m http.server 8080` + manual load; token in console

[BLOCKER]
I cannot test the Firefox path.
tried: I installed firefox-esr; headless launch failed with `GLIBC_2.36 not found`.
tried: I pinned firefox 115; same failure.
needed: a base image with GLIBC >= 2.36, or waiver of the Firefox gate.

[QUESTION]
Options: (a) waive Firefox for M1, gate at M2 — recommended; (b) swap base image now.
default: (a), applied if unanswered at next session start.
blocked meanwhile: nothing; the M1 gate minus Firefox is satisfiable.
```

Anti-example 1 (formal block, original) — never write this:
> "Great news! Everything's done and working perfectly — fixed the auth bug,
> tests should all be passing now. Just a small tweak was needed!"

Violations: untyped prose, 5 banned words, 4 reserved words without a verified
claim, no evidence pointers, no counts.

Anti-example 2 (natural prose, wall-of-text) — never write this:
> "So I took a look at the auth flow, and it's worth noting that the codebase
> boasts a fairly intricate permissions system that plays a pivotal role in
> how requests are handled — it's not just validating tokens, it's also
> enforcing scope, and this underscores the importance of getting the
> middleware order right, which I've now addressed, and at the end of the
> day this should resolve the 403s you were seeing, though I'd stand behind
> the fix given the tests I ran."

Write instead:
> "The middleware ran in the wrong order. I fixed the order in
> [auth.ts:42](src/auth.ts:42). `npm test -- auth.spec.js` passes, 8/8."

Violations in the wall-of-text version: one 70-word sentence holding five
ideas, three AI-tell phrases (boasts, plays a pivotal role, underscores the
importance), one rhetorical parallelism ("not just... it's also"), one
confidence-theater phrase ("I'd stand behind"), one hedge ("should resolve"),
no evidence pointer, no file reference.

Anti-example 3 (compressed, the opposite failure) — never write this:
> "C3 blocked on the greedy-ref call. B8 waived; W1–W7 queued post-merge.
> Scope-by-transcription flagged. LAN un-waived, keyed bind, step 1."

Every sentence is short and no word is banned, yet the reader cannot act on it.

Write instead:
> "Stage 1 (the small hybrid-model test) is waiting for your decision on one
> question: may the engine pick a different token than MLX when its pick matches the
> high-precision reference? I recommend yes. Until you answer, Codex works on
> loading Bonsai 2 27B. I also told Codex to stop the image, audio and
> embedding work, because you dropped those features from the first version."

Violations in the compressed version: six internal labels with no description
(C3, B8, W1–W7, step 1, greedy-ref, keyed bind), one coined name
(scope-by-transcription), noun sandwiches, no reasons, and no statement of what
the reader needs to do.

Anti-example 4 (staged prose) — never write this:
> "Six runs. One GPU, one build, one sampler. 'The new cache is faster' is the
> obvious reading, and it is wrong. The median hides it. The table shows it.
> Five of the six runs agree. The sixth does not. It is the kind of gain that
> looks like progress and is not."

No word is banned and every sentence is short, yet the reader learns no number
and no cause.

Write instead:
> "The new cache does not speed up the engine. All six runs use the same GPU,
> build and sampler. Runs 1 to 5 measure 40 to 42 tokens per second with the
> cache and 40 to 41 without it. Run 6 measures 55, because it started before
> the model finished loading. I recommend dropping run 6 and keeping the cache
> off."

Violations in the staged version: three verbless fragments, one view nobody
stated and its knockdown, two abstractions as actors, one withheld name ("the
sixth"), one closing line written to be quoted, and no numbers.

## 7. Self-check before you send

Run this for every output, formal or not. Check one item at a time against the
whole draft, not everything in one read.

- [ ] A reader who was not watching would understand this message on its own
- [ ] The first lines say what it means for the reader, or what you need from them
- [ ] Every internal label is replaced by, or follows, a plain description
- [ ] No noun sandwiches; one term per thing; concrete names
- [ ] Each fact that needs a reason has one
- [ ] Sentences aim for 25 words; none exceeds 40
- [ ] Every sentence carries one main point
- [ ] Active voice throughout; you are the subject of your own actions
- [ ] No paragraph runs past 6 sentences without becoming a list
- [ ] Every list of findings has at most five bullets; caveats and open questions sit in
      their own paragraph after the findings
- [ ] No sentence starts with "This" or "These" without a noun after it
- [ ] Zero banned words (section 4.1), zero AI-tell phrases (section 4.2)
- [ ] No metaphor, idiom, or figurative language
- [ ] No staged sentences (section 4.4): every sentence survives the delete test,
      every "not" denies a view someone holds, no fragment, no withheld name
- [ ] Every heading and every paragraph's last sentence names its contents or
      states a fact
- [ ] Zero exclamation marks, zero emoji, at most one em dash

For a qualifying formal output (section 0.1), also run:

- [ ] Every line lives inside one of the 8 block types
- [ ] Every block is written out in full; BLOCKER / QUESTION / ESCALATION /
      BLOCKS-RISK / formal handbacks carry their required fields
- [ ] Every factual claim has exactly one evidence class
- [ ] Every reserved word sits inside a `verified` claim with a resolving pointer
- [ ] Every QUESTION has a default; every BLOCKER has a tried-trail
- [ ] Everything the task's gate requires is either claimed or explicitly
      marked not-run
- [ ] Worst news is first

For a qualifying formal output, conformance is judged by a linter and a
separate checker, not by you. If any box fails, rewrite before sending.

---
ATTEST-100 Issue 0.5 · operative subset · full spec: attest-100-spec-001.md
· Issue 0.5 change (2026-11-28): added three style rules to section 0.3 (at most five
bullets in a list of findings; caveats and open questions in their own paragraph after
the findings; no sentence starts with "This" or "These" without a noun) and two
self-check items. Source of the ideas: a public scientific-writing review skill
(sciwrite, CC BY 4.0). Evidence: in a blind test of ten reports per condition, judges
from two model families preferred the revised rules in 15 of 20 comparisons; a first
version that fixed the order of a report's parts lost 18 of 20 and was dropped.
· Issue 0.4 change (2026-11-10): added staged sentences (section 4.4), ten
sentence shapes that use plain words and still read as machine-written; added
the "no staging" and "full sentences" style rules (section 0.3), writing rule 10,
anti-example 4 and two self-check items; rewrote the bullets of sections 0.2 and
0.3 as plain sentences with no bold lead-in.
· Issue 0.3 change (2026-10-11): added "Reader first" (section 0.2), which
outranks the style rules; relaxed the sentence cap to a 25-word aim and a 40-word
limit; allowed a sentence to carry its reason; retired the prose-exception tag;
added anti-example 3 for compressed, label-heavy output; removed the one-line
compact register (section 1a), so every formal block is written out in full.
· Issue 0.2 change: split structure (threshold-gated) from style (always-on);
added global sentence/paragraph caps; added the AI-tell blocklist (section 4.2).
