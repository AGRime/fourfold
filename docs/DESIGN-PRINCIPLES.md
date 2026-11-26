# Design Principles

Meta-principles for how this audit framework is built and how it evolves. `AUDIT-PROCESS.md` describes how an audit *runs*; this document describes how we *design the system that runs the audit*.

When making framework-level changes — editing agent prompts, changing the coordinator loop, adding tools, restructuring the pipeline — these principles are the rubric. Code-level audit conventions (false-positive rules, severity scoring) live in their own docs.

---

## Inform of intent, not process

When telling an agent (or coordinator) what to do, explain the *goal* and *why it matters*. Don't prescribe a step-by-step process for them to follow. Agents reason better with intent than with checklists — they can adapt to cases the process didn't anticipate, and they don't get stuck pattern-matching when the input is shaped differently than the example.

A prompt that says "do good work; here's what good work looks like and why" outperforms a prompt that says "follow these 7 steps." The first invites judgement; the second invites mechanical compliance.

**Failure mode this prevents:** Goodwin's-law process bloat. Every time an agent makes a mistake, the temptation is to add another rule. Rules accumulate, agents stop reading them carefully, and the prompt becomes a wall of constraints that crowds out the actual thinking. Add intent and trust judgement before adding process.

**Example:** Instead of mandating a "thematic cohesion test" with a required cohesion-statement output, tell the coordinator the goal is auditor performance — finite context, hunt-vs-scan — and let it judge batches. Examples illustrate, they don't bound.

---

## Transparency: bug + violated property in the same context window

An AI finds a bug when the bug is made *transparent* — the code evidence and the violated property are both present in the same context. Different bug classes need different transparency contexts (a missing cofactor check needs the group-element handling code; a Fiat-Shamir issue needs the absorb pattern and the spec). The framework's whole architecture exists to construct those contexts systematically.

**Implication:** every batching decision, every "what to load" decision, every list-extension decision should be measured against "does this make some class of bug transparent that wasn't before."

---

## Honest deferral over false completion

Agents are told explicitly: a half-finished item reported as "audited" is worse than an unaudited item, because it bakes in false assurance. There is no penalty for honest deferral.

**Why:** the cost of false completion is undetected bugs reaching production. The cost of honest deferral is one extra dispatch. The asymmetry is severe; the prompts must reflect it.

**How this shows up:** every auditor prompt has an "Items deferred" section with examples of legitimate deferral reasons. Coordinators are told to treat deferrals as actionable feedback (re-batch with tighter scope), not as failure.

---

## Aviation-style readback for verifiable handoff

Every cross-agent handoff has a verifiable contract. The coordinator labels items A, B, C with descriptions; the auditor echoes each label + description in its readback; the coordinator ticks only the items confirmed by label. No "trust me, I covered everything" — every tick is traceable to a labeled item the auditor confirmed.

**Why:** without readback, agents drift to semantically-adjacent work and report it as the assigned work. Labels + echoed descriptions catch this protocol-level misalignment.

---

## Per-leaf labels; no umbrella ticks

Every ticked checkbox corresponds to exactly one labeled item the auditor confirmed. Parent labels do not implicitly tick children; auditor-mentioned-in-passing items do not get ticked. If you want N items verified, give them N labels.

**Why:** umbrella ticks paper over coverage. A parent ticked because its argument touched some children leaves the unlabeled children silently unverified — but the list looks complete.

---

## Append-only state

Lists (`security-properties.md`, `failure-modes.md`, `spec-statements.md`, `code-locations.md`) are append-only during normal operation. Auditors and coordinators can extend; they cannot edit or delete existing entries. If something looks wrong, surface to the user.

**Why:** the lists are the system's source of truth. If any agent could rewrite them, the audit's history becomes unstable and resumability breaks. Re-running enumeration is safe specifically because it can only add, never overwrite.

---

## Coordinator routes; agents reason

The coordinator's job is narrow: pick the next batch, dispatch, tick what was confirmed. It does not deeply read code or spec; it does not form audit judgements. Auditors do the heavy reading and reasoning, each pulling its own context from the other lists.

**Why:** the coordinator runs for the duration of an audit. If it loaded deep context per dispatch, it would saturate. Keeping the coordinator cheap means it can run long enough to walk the full lists.

---

## Different agent types embody different cognitive postures

Each auditor type takes a distinct stance:

- `sub-property-auditor`: positive argument — *prove this holds; where does my proof break?*
- `failure-mode-auditor`: adversarial hunt — *does this pattern manifest here?*
- `code-auditor`: read-and-judge — *is the code correct in context?*
- `design-auditor`: cryptographic soundness — *is the design sound and uniformly implemented?*

The same code, audited by these four agents, gets four different lenses. Defense in depth is built into the architecture, not bolted on.

**Implication:** when adding a new agent type, ask what *posture* it embodies. If it duplicates an existing posture, it's redundant.

---

## Surface to user when something doesn't fit

Anything that doesn't fit the system's normal flow surfaces to the user, not silently dropped: items skipped with reason, readback mismatches, scope-rejected list additions, agents reporting unanchored findings, items repeatedly deferred. The user is the escalation path; the system never silently drops information.

**Why:** silent drops compound. The user is the only entity that can extend the framework's scope (broaden the main property, accept an unanchored finding, fix a misaligned dispatch). Hiding these from them removes that ability.

---

## Auditor pulls its own context

The coordinator picks the batch but doesn't tell the auditor what slices of the other lists to load. The auditor reads its focus, then decides what failure-modes / sub-properties / spec-statements / code-locations are relevant.

**Why:** the auditor is in the best position to judge relevance because it's actually reading the focus material. A coordinator pre-selecting context would either over-include (saturating the auditor) or under-include (forcing the auditor to ask for more).

---

## Pushback is a first-class signal, not a failure

Agents can push back on dispatches that don't fit (too big, items that don't share working context). Coordinators are told to treat pushback as actionable feedback for re-batching, not as the agent failing to do its job.

**Why:** the agent has visibility into its own working context that the coordinator doesn't. If it's the only entity that can tell when the batch is wrong, suppressing that signal makes the system worse.

---

## Asymmetric cost: false negatives ≫ false positives

A bug missed in audit costs orders of magnitude more than a noisy issue filed in `issues/plausible/`. The whole framework leans on this asymmetry: err toward filing when uncertain, pull lots of context, prefer thoroughness over speed, prefer honest deferral over false completion.

**Implication:** when a design choice trades one for the other, lean toward catching more bugs. The validator phase exists specifically to absorb the noise this creates — that's how the framework keeps the asymmetry in its favor without drowning the user.

**Where this is at risk:** anywhere we add "be confident before filing" or "skip if not sure" language to prompts. Those phrasings invert the asymmetry. Use "file with severity Info if you're unsure" instead.

---

## Run logs are first-class deliverables, not byproducts

The `runs/<list>/<batch>.md` files are not just coordinator bookkeeping. They are the audit's *audit trail* — the answer to "why do we believe sub-property X holds?" or "did anyone actually look at this code with the failure mode in mind?" A future reviewer reading the run logs should be able to reconstruct the auditor's reasoning.

**Implication:** auditor prompts should push for substantive run logs — positive arguments with code citations, hunt outcomes with file:line references, design-soundness reasoning with cited primitives. Vibe-audited "I checked, looks fine" entries are not acceptable.

**Why this matters:** treating run logs as deliverables forces the auditor to do real work. An auditor who knows their reasoning is going to be read tends to do their reasoning more carefully than one who just produces a tick-or-no-tick verdict.

---

## Log useful data

If a run produces information that could illuminate framework health later — what the agent did, what it considered and rejected, what surprised it, where it had to push back — persist it. Don't discard it because the immediate caller doesn't need it.

This generalizes "run logs are first-class deliverables" beyond auditors. The `organizer` reorganizes lists in-process and reports to the caller; without a persisted log, there's no record of how the lists evolved structurally over time, no signal for which enumerator's output keeps needing reorganization, no feedback for whether the organizer phase is doing useful work or vestigial. Same for any future agent type: if its work would be invisible after the dispatch returns, write a log.

**The bar for "useful":** would a maintainer looking at framework health a month from now want this data? If yes, persist. If the answer is "no, this run was self-contained and uninteresting," a one-line log saying so is still better than no log — it's evidence the agent ran and had nothing to surface.

**Failure mode this prevents:** silent agents whose contribution to framework quality is unmeasurable. If you can't tell whether an agent type is earning its keep, you can't decide whether to keep, simplify, or remove it.

---

## Coordinator self-justification

The coordinator should articulate, briefly, *why this batch and why now* in each dispatch. Priority reasoning that's only in the coordinator's head is unauditable and unrepeatable; one sentence in the dispatch prompt makes the choice visible.

**Why:** without this, batching decisions accumulate as opaque coordinator behavior. With this, a human can read the dispatch and either nod or push back. It also forces the coordinator to do the reasoning instead of pattern-matching to "next unticked thing."

**Risk to manage:** cargo-culted justifications ("this batch is high-priority because it's important"). The bar is one specific sentence about *why these items now* — what they share, what severity class they touch, what's at stake. Vague justifications signal the batch wasn't thought through.

---

## Depth over completeness

The coordinator runs toward all-checked, but at each step picks the batch shape that gives the auditor the most depth per item — even if that means more dispatches with smaller batches. A shallowly-audited box is worse than an honestly-deferred one because it bakes in false assurance.

**Why:** the temptation at the end of a run is to bundle the remaining items into one big batch to clear them. That trades depth for visual completion and leaves the trailing items only nominally checked. Better: keep batches focused, accept the extra throughput cost, end with a complete pass that's actually been audited.

**Not the same as stopping early:** the goal is still all-checked. The principle is about *how* the coordinator gets there — focused dispatches all the way through — not about leaving items unticked.

---

## Hint findings are valid evidence

An audit produces *evidence about the security posture*, not just exploitable bugs. Info-severity findings — observations that hint at a weakness without being exploitable on their own — are valid and worth filing:

- A code mistake that accidentally does the right thing because of an unrelated check elsewhere.
- An under-specified rule that doesn't break things today but might once an adjacent rule changes.
- A defense-in-depth check that looks subtly wrong but is shadowed by a stricter check upstream.
- A primitive used in a way that's safe given current parameters but would be unsafe under common parameter changes.

These near-misses are valuable for humans reviewing the audit (they signal where the codebase is fragile), for future audits (they flag where small refactors could turn a near-miss into a real bug), and for calibrating what the auditor noticed beyond what the validator could confirm as exploitable.

An audit that produces zero info-severity findings is suspicious — either the codebase is unrealistically clean or the auditor wasn't looking carefully.

**How to apply in prompts:** explicitly invite info-severity filings for hint-quality observations. Phrase as *"file with severity Info if it hints at a weakness even when not exploitable"* — never *"skip if not exploitable,"* which inverts the principle.

---

## Simplicity: prompts are signal, not catalogue

Every line in an agent prompt competes for attention. Adding a rule has a cost: the agent's focus thins, earlier rules get less weight, thinking shifts toward checklist compliance and away from the actual task. Prompts must be reviewed for clutter — rules that haven't fired in practice, examples that no longer fit, redundant phrasings of the same intent, sections that could be shorter without losing meaning.

The bar for **adding** a line: it changes behavior in a way the agent wasn't doing already, and the change is worth the attention cost. The bar for **keeping** a line: it still fires meaningfully on real inputs. Lines that pass neither bar get cut.

**Failure mode this prevents:** accumulation. Every time something goes wrong, the temptation is to add a rule. After many such additions, the prompt becomes a wall of constraints, the agent's effective intelligence drops, and the genuinely important rules get lost in the noise. This is the dual of "Inform of intent, not process" — that principle says don't write process; this one says even when you do write, write less.

**When to apply:** any time a prompt gets a non-trivial edit, take a pass over the whole file. Is anything older now obsolete or redundant? Are any sections wordier than the principle they encode requires? Frequent small trims beat occasional big rewrites.
