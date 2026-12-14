# Audit Process

This framework audits a codebase against a named security property (e.g. balance integrity, privacy, DoS resistance). Each audit is a directory under `audits/<slug>/` that accumulates markdown artifacts across four stages.

**Audits are strictly isolated.** Every agent operates only on the audit directory it was dispatched for. Do not read any other `audits/<slug>/` directory — other audits have different scope, different property statements, and different seed content; reading them biases your output with a different audit's thinking and wastes tokens. The format you need is defined in this doc and in the command / agent prompts; you do not need an example from another audit.

## Domain overlay: `agrime`

If the **Ecosystem** line at the top of `audits/<slug>/security-properties.md` names `agrime`, read `docs/AGRIME-DOMAIN-NOTES.md` as a mandatory companion to this document. It contains the canonical property names, seed bug patterns, and build/test notes for AGRime's ZK circuits, post-quantum ratchets, formal proofs, cross-chain contracts, and oracle code. Do not load or apply that overlay to `zcash`, `nu8`, or any other ecosystem.

## Guiding principle

An AI finds a bug when the bug is made **transparent** in its context window — when the code/design evidence and the violated property are both present together. Different bug classes require different contexts. The framework's job is to construct those contexts systematically enough that, for a given security property, any bug violating that property has a good chance of being surfaced.

This decomposes into two jobs:

1. **Enumeration**: produce clean, exhaustive checklists of the sub-properties, failure modes, spec statements, and code locations that bear on the security property. Recall here bounds the whole pipeline's recall.
2. **Auditing**: for every item on the enumerated checklists, dispatch an auditor agent with that item as its focus. The agent constructs its own working context from the other lists.

Enumeration and auditing are separated because enumeration is cheap relative to auditing, and because the enumerated lists are human-reviewable markdown — a human can spot "something is missing from this list" in a way they cannot spot "something is missing from a stream of audit output."

## Read, don't grep

An important principle for every enumerator: **you cannot find things by grepping**. The relevant code or spec content may contain no obvious keyword — a consensus rule might be enforced by a nameless helper function, or a cryptographic subtlety might be hidden in an idiomatic algebraic expression. Grep is a way to orient quickly, never a substitute for reading and understanding.

Every enumerator prompt asks agents to actually read the code and spec they're reasoning about, not to surface candidate items via keyword match. Grep and other string-search tools are allowed for initial orientation and for fan-out after a file has been understood, but must not be the dominant verb of exploration.

## Pipeline

0. **Get an ecosystem ready** — once per ecosystem, not per audit. An ecosystem is a checked-in recipe in `ecosystems/<eco>/` (`clone.sh`, `ECOSYSTEM.md`, `research.md`) for everything needed to audit a system. `/audit-ecosystem-new` creates one, `/audit-ecosystem-update` brings it up to date, and `/audit-ecosystem-activate` runs its clone script into `targets/<eco>/`, refreshes its research, checks it builds, and writes `context/<eco>/TARGET.md`, which every agent reads. For something cloned into `targets/<name>/` by hand, `/audit-context` does the same as a one-off. `docs/TARGET-LOOKUP.md` is the procedure all four follow. `/audit-init` runs activation or `/audit-context` when `TARGET.md` is missing.

1. **`/audit-init <slug>`** — interactive. Prompts the human for a main security property paragraph (what it is, what's in scope, what's explicitly out of scope) and proposes seed examples for the user to critique. Picks the audit's ecosystem and records it at the top of `security-properties.md`. Writes `audits/<slug>/security-properties.md`, seeds `failure-modes.md`, creates empty `spec-statements.md`, `code-locations.md`, `dropped.md`, and issue / runs directories.

2. **`/audit-expand <slug>`** — runs all four enumerator agents in a fixed-point loop (cap 3 rounds). After each round, the `organizer` agent reorganizes the lists (regroup siblings, split fat categories, merge near-duplicates). Each enumerator adds items wherever they fit; items that fall outside the main property paragraph's scope, or below their list's granularity floor, are moved to `dropped.md` in a finalize pass at the end.

   When a single list looks thin, hand-edit `audits/<slug>/<list>.md` directly or re-run `/audit-expand` (cheap to re-run; the enumerators are append-only and won't overwrite). For meta-level recall failures (a class of bug not represented anywhere; a file in `targets/` not enumerated), use `/audit-find-blindspots`.

3. **`/audit-execute <slug>`** — walks the lists by **dynamic coordinator priority**. At each step the main thread reads the current state of all four lists and picks the highest-priority small batch of unchecked items across every tree, then dispatches the matching auditor for that list type. Ticks what the auditor confirms and repeats until all items are checked (or the user interrupts). No stored priority state — priority is re-evaluated fresh each step based on current list contents.

4. **`/audit-validate <slug>`** — runs `issue-validator` on every file in `issues/plausible/`, moving each to `issues/confirmed/` or `issues/invalid/` with an updated Validation Information section.

5. **`/audit-variant-sweep <slug> <issue-file>`** (optional, after a confirmed finding) — names the construct that caused the bug, enumerates every instance of it across the audit's scope, classifies each with a verdict taxonomy, and dispatches `code-auditor` per cluster. The known bug's site is included without being singled out, as a calibration check on the sweep itself.

## Artifacts

```
ecosystems/<eco>/          # checked in, shared with other auditors
  clone.sh                 # fetches everything under review into targets/<eco>/; safe to re-run
  ECOSYSTEM.md             # scope, specs, implementation groups, skips, how to build and test
  research.md              # past audits and known vulnerabilities, with links
targets/<eco>/             # not checked in: what's under review — the code, its specs (repos, plus single
                           #   documents under specs/), and security-critical dependencies under deps/
context/<eco>/             # not checked in: supplementary material, not itself audited
  TARGET.md                # ECOSYSTEM.md plus what's actually checked out: commits, versions, build results
  docs/                    # past audit reports and other write-ups
audits/<slug>/             # one audit's state; many audits can share one ecosystem
  security-properties.md   # Ecosystem line, main property paragraph, nested checkbox tree
  missing.md               # things auditors needed that aren't in targets/<eco>/; read by /audit-ecosystem-update
  failure-modes.md         # nested checkbox tree
  spec-statements.md       # tree of quoted spec and design-document statements with ID slugs
  code-locations.md        # file-primary tree grouped by implementation group (per context/<eco>/TARGET.md); each file has sub-items describing every relevant thing inside it
  dropped.md               # append-only scope/floor rejections with one-line reason per item
  issues/
    plausible/   confirmed/   invalid/
  poc/<issue-slug>/        # proof-of-concept harnesses, patches, and output, with a README; never in /tmp
  variant-sweeps/<sweep>.md # exhaustive instance lists from /audit-variant-sweep
  runs/
    sub-properties/<node-slug>.md      # sub-property-auditor logs
    failure-modes/<node-slug>.md       # failure-mode-auditor logs
    code-locations/<node-slug>.md      # code-auditor logs
    spec-statements/<node-slug>.md     # design-auditor logs
```

## Four list types, four auditor tiers

Each list has a distinct auditor tier. One list, one auditor, one axis of attention:

| List | Auditor | Prompt posture |
|------|---------|----------------|
| `security-properties.md` | `sub-property-auditor` | Positive argument that the sub-property holds; gaps become plausible issues |
| `failure-modes.md` | `failure-mode-auditor` | Pattern-hunts for one specific failure mode across the codebase |
| `code-locations.md` | `code-auditor` | Local careful read, no specific bug hypothesis; finds anything wrong w.r.t. main property |
| `spec-statements.md` | `design-auditor` | Audits the design itself (protocol, cryptographic) for flaws |

The `code-auditor` is the "no-hypothesis" tier: it complements the pattern-hunting `failure-mode-auditor` by catching bugs that don't match any pattern someone thought to enumerate, and complements the positive-argument `sub-property-auditor` by reading code carefully without being biased by a specific claim.

The `design-auditor` is for design-level issues — cryptographic unsoundness, protocol composition bugs, under-specification — that would be missed by a code-focused audit no matter how thorough the code review is.

## Lists are clean markdown

The four list files contain only the list items (checkboxes for all four list types, in tree structure). No inline justifications, no provenance annotations, no agent tags. Scope and granularity are enforced **at add-time** by the enumerators reading the main property paragraph and `GRANULARITY-FLOORS.md`; items that fail either check either don't enter the list, or are moved to `dropped.md` in the finalize pass with a one-line reason.

This keeps list files small for every agent that consumes them, and keeps them scannable by humans.

## Tree lists and redundant auditing

All four list files are **checkbox trees**. Every node — internal nodes and leaves alike — has its own checkbox and is its own audit plan item. The coordinator dispatches auditors on very small batches: one to three closely related items, never more than four.

An internal node and each of its children are audited separately. The internal-node run sees the whole subtree in context (catches composition bugs that span children); each child-node run is a focused deep dive. This redundancy is a feature: different contexts surface different bugs.

The `##` headings in `spec-statements.md` and `code-locations.md` carry no checkbox and are not dispatched.

## Scope guards

Three mechanisms prevent runaway scope (e.g. an audit of balance integrity expanding into SQL injection):

1. **Main security property paragraph** at the top of `security-properties.md`. Read by every enumerator on every call. Items that don't clearly violate the stated property are rejected at add-time or moved to `dropped.md` in the finalize pass. This is the single most important artifact in the audit — it's the scope boundary, and every downstream mechanism depends on it being tight.

2. **Granularity floors** (`docs/GRANULARITY-FLOORS.md`). Per-list floors on how specific an item may be. Floors stop items from fractally expanding into individual bugs.

3. **Round cap** of 3 rounds in `/audit-expand`. If a fourth round would find something important, the property paragraph or a floor is wrong and should be fixed, not compensated for with more rounds.

## First-run versus expand-on-hints

Every enumerator detects its invocation mode from the state of its owned list file:

- **First-run mode** (the list is empty or only contains seed items): the enumerator does a thorough, careful exploration from scratch — reading the spec, reading the code, drawing on the bug taxonomy, thinking about what should be there. This is where most items come from.
- **Expand-on-hints mode** (the list is already populated): the enumerator does not redo the full exploration. It reads the other three lists carefully for items that imply missing entries in its own list, and adds only those.

Without this distinction, second and third rounds redo the same exploration as the first and add little.

## Cross-list bubbling during expansion

The four enumerators inform each other round by round. The round order is: spec-statements (extracts the normative content) → properties (decomposes the main property, informed by the spec) → code-locations (finds the code, oriented by the sub-properties and spec statements) → failure-modes (negates the other three lists and fires backdoor framing). A failure mode with no matching sub-property gets one from the next round's properties pass.

- **Top-down**: from `security-properties.md` → seeds `failure-modes.md`, `spec-statements.md`, `code-locations.md`. For each sub-property, what would break it? What spec section defines it? What code implements it?
- **Bottom-up**: scanning spec and code seeds `failure-modes.md` (and occasionally `security-properties.md` directly). For every check, validation, constraint, or piece of security-relevant logic, ask "if this were missing, wrong, or circumventable, would it break the main security property?"

A failure mode whose violation doesn't currently map to any sub-property (but does plausibly violate the **main** property paragraph) is kept, not dropped: the next round's `properties-enumerator` will add the missing general-level sub-property. The granularity floor ensures bubbling doesn't create one sub-property per failure mode — general-level sub-properties group related failure modes.

Backdoor framing is an explicit generative aid when direct inspection is stuck: "what's the minimal malicious patch a hostile committer could land here that would break a security property and be hardest to catch?" Every plausible backdoor points to a failure mode the audit must guard against.

## Organizer pass per round

After each expansion round (within `/audit-expand`), the `organizer` agent runs across all four list files. Its job is structural: regroup siblings under appropriate parent categories, split categories that got too fat, merge near-duplicate items. It does not add new items, and does not change the wording of existing items beyond merging.

Organization-then-enumeration bootstraps recall: once items are grouped, the next round's enumerators can see a category with three entries and ask "what else belongs here?" — which is how categorization surfaces more items.

## Dynamic priority during execution

`/audit-execute` does not rely on a stored priority order. At each step, the main thread reads the current state of all four lists and makes a fresh priority judgment: which small batch of unchecked items, anywhere across any tree, is highest-priority now? Priority = estimated severity × likelihood of presence. Then the matching auditor runs on that batch, the coordinator ticks the items the auditor confirms by label, and the loop repeats.

The coordinator mixes the four lists: it never finishes one list before starting the next. Each list is a different lens on the same code, and a finding through one lens changes what's worth looking at through the others. A sub-property argument that won't close points at code worth a careful read; a failure-mode hunt that turns something up points at a sub-property worth re-arguing.

This also lets sub-items of low-priority parents be audited early when they are individually high-priority, and lets the coordinator re-prioritize based on what recent audit runs have surfaced.

## Human steering

The four list files are designed to be human-edited between any two commands. Reviewing and editing the lists is where expert judgment enters the system; the commands are tools the human drives, not an autonomous pipeline (`/audit` is the exception — it runs everything start-to-finish without human intervention, but is optional and advisory).

Typical flow: run `/audit-init`, run `/audit-expand`, read all four list files, edit them (add missing items, remove clearly irrelevant ones, merge near-duplicates, adjust granularity), then run `/audit-execute`. If execute surfaces weak results in an area, edit the relevant list item or add new items, re-run `/audit-execute` — the checkbox mechanism ensures only new/unticked items are re-audited.

## Security focus on every auditor run

Every auditor run is scoped to a specific tree-node path. Every issue filed must cite that path (or another appropriate path within `security-properties.md`) as the security property being violated (in the **Violates security property** field of the issue template). Issues that do not clearly tie to a path in `security-properties.md` should not be filed as plausible; the auditor should either (a) skip them, or (b) if they genuinely violate the main property paragraph but no sub-property covers them, note this back to the user for consideration during the next round of enumeration.

This discipline cuts false positives: auditors cannot spray arbitrary bugs; every finding is anchored to a named property.

## Out of disk space

If a build, test, clone, or file write fails because the disk is full or nearly full, stop. A subagent reports it to its coordinator instead of finishing its batch; the coordinator stops dispatching and tells the user that the audit is running into disk space problems, how much is free, and what was in progress. Don't work around it by skipping the step that needed the space.

## Resumability

Everything is a file in `audits/<slug>/`. `/audit-expand` appends to lists; the `organizer` reorganizes in place; `/audit-execute` ticks checkboxes as items complete. Re-running any command continues from the current state. If you version your audits (see `.gitignore`), `git log audits/<slug>/` is the audit trail.
