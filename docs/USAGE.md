# Using fourfold

The README covers getting started. This is the longer version.

## Commands

```
> /audit-ecosystem-new <name> <url or description>  # create ecosystems/<name>/: clone script, description, research
> /audit-ecosystem-update <name>  # bring an ecosystem up to date, including what audits flagged as missing
> /audit-ecosystem-activate <name> # fetch it into targets/<name>/, refresh research, check the build, write context/<name>/TARGET.md
> /audit-context <name or url>    # the same for something cloned into targets/<name>/ by hand, without an ecosystem
> /audit-init <slug>              # interactive; helps write the security property paragraph
> /audit-expand <slug>            # fills in the four checklists (up to 3 rounds)
> /audit-find-blindspots <slug>   # adversarial pass *against the audit itself*: what is this audit not seeing?
> /audit-execute <slug>           # dispatches one auditor per batch, picks priority dynamically
> /audit-extract-from-logs <slug> # editorial pass: file Info-severity issues for hint-quality observations the auditors recorded but didn't file
> /audit-validate <slug>          # triages plausible issues with adversarial second-look
> /audit-variant-sweep <slug> <issue> # after a confirmed finding: find and classify every instance of its root cause
```

Between any two stages you can hand-edit `context/<name>/TARGET.md` and the files in `audits/<slug>/`. This is the primary steering mechanism.

## How it works

See `docs/AUDIT-PROCESS.md` for the full pipeline description. Short version:

The framework is built around a guiding principle: an AI finds a bug when the bug is made **transparent** in its context window — when the code evidence and the violated property are both present together. The framework's job is to construct those contexts systematically.

For a given security property, `/audit-expand` produces four checkbox-tree lists:

1. **`security-properties.md`** — sub-properties that together imply the main property.
2. **`failure-modes.md`** — pattern-level ways each sub-property gets violated. Generated both top-down (from the taxonomy of known bug classes) and bottom-up (by reading every security-relevant check/validation/constraint and asking "if this were missing, wrong, or circumventable, would it break a property?").
3. **`spec-statements.md`** — verbatim quoted statements, rules, constraint definitions, and design passages from the target's specification and design documents, with ID slugs, organized as a tree by source document.
4. **`code-locations.md`** — descriptive entries saying what each piece of code does, at function/block/type granularity, grouped by implementation group. When the target has parallel implementations of the same rule, the coordinator batches them together so the auditor can compare them side by side.

After each expansion round, an `organizer` agent regroups siblings, splits fat categories, and merges near-duplicates. Each enumerator detects first-run vs expand-on-hints mode automatically based on the state of its list.

`/audit-execute` acts as a coordinator: at each step it re-reads the four lists, picks the highest-priority batch of related unchecked items across all four trees (severity × likelihood × 1/cost), dispatches the matching auditor for that list type, ticks only the items the auditor confirms it covered, and repeats. Four auditor tiers: `sub-property-auditor` (positive argument), `failure-mode-auditor` (pattern-hunt), `code-auditor` (no bug hypothesis, just read carefully), `design-auditor` (cryptographic/protocol design review on spec-statements). Every issue filed must anchor to a path in `security-properties.md`. `/audit-validate` triages plausible issues into confirmed or invalid.

Scope is kept tight by three mechanisms: the main property paragraph at the top of `security-properties.md` (human-written, rejects anything that doesn't clearly violate it), per-list granularity floors (`docs/GRANULARITY-FLOORS.md`), and a 3-round cap on expansion.

## Escape hatches and follow-ups

`/audit-find-blindspots` and `/audit-extract-from-logs` work outside the four-list discipline. `/audit-variant-sweep` follows up a confirmed finding.

`/audit-find-blindspots` is the explicit escape hatch from the framework's own scoping. Every other agent works *inside* the four lists; the blindspot-hunter looks *at* them, asking what classes of bug, adversary, time-window, or seam-between-lists the audit isn't engaging with. Includes a Phase 1.5 coverage scan that diffs every source file under `targets/` against the file paths in `code-locations.md`, so files the enumerator missed are surfaced as proposed additions. The agent writes a full report at `audits/<slug>/blindspots/<timestamp>.md` containing every observation it formed, plus "Proposed property-statement revisions" and "Proposed list additions" sections drafted ready-to-apply. The slash command then walks the user through the proposals one by one (yes / no / edit) and applies confirmed ones. Run it after `/audit-expand` to spot list gaps, or after `/audit-execute` to see what got systematically under-attended.

`/audit-extract-from-logs` walks every run log, finds fragility evidence in "Out-of-scope observations" / "Notes" / "Items deferred" sections, and re-frames each one as an Info-severity issue in `audits/<slug>/issues/extracted-from-logs/`. It does not invent new analysis — it only re-frames what auditors wrote. The agent also surfaces recurring patterns across run logs as proposed list additions, which the slash command walks the user through for yes/no confirmation before applying. Run it after `/audit-execute` and before `/audit-validate`. The post-hoc extraction loop is generative: extracted findings become targets that the next audit's adversarial-second-look validator (or next `/audit-execute` run) often upgrades to higher severity.

`/audit-variant-sweep` turns "one bug means many bugs" into an exhaustive pass. It names the construct that caused a confirmed bug (say, every witness value that is assigned rather than copied, or every call that deserializes a group element without a canonicality check), enumerates every instance across the audit's scope, and has `code-auditor` classify each one. The known bug's site goes in like any other, so if the sweep fails to flag it, you know the sweep is broken.

Auditors and validators test their hypotheses by running code where they can, and keep the harness, patches, and output in `audits/<slug>/poc/<issue-slug>/`. They never edit `targets/` in place.

## Directory layout

- `.claude/` — agent definitions (`.claude/agents/`) and slash commands (`.claude/commands/`).
- `docs/` — audit process docs, granularity floors, false-positive guide, issue template. Read by every agent on every call.
- `ecosystems/<name>/` — checked in and shared: `clone.sh`, `ECOSYSTEM.md`, `research.md`.
- `targets/<name>/` — what's under review, one directory per ecosystem: the code, its specs (spec repos alongside the code, single documents under `specs/`), and its security-critical dependencies under `deps/`. Clone repos here yourself or let `/audit-context` do it; symlinks to checkouts elsewhere work outside the devcontainer.
- `context/<name>/` — supplementary material that isn't audited: `TARGET.md`, past audit reports under `docs/`, and `research.md` for a target with no ecosystem.
- `audits/<slug>/` — one directory per audit. Contains the four enumerated lists, `dropped.md`, an `issues/` tree (`plausible/`, `confirmed/`, `invalid/`), proof-of-concept harnesses under `poc/`, and per-auditor run logs under `runs/`.
- `.devcontainer/` — sandbox definition.

## Tips

- **The main property paragraph is the highest-leverage artifact.** Everything downstream depends on it being tight. Spend time on `/audit-init` — it asks the scope and blind-spot questions that stop the audit from drifting. If the audit is surfacing lots of out-of-scope findings, the property paragraph is probably too broad.
- **Check `context/<name>/TARGET.md`.** If it misses the design book, names the wrong normative source, or lists something important under **Not fetched**, the spec-statements list is built from the wrong material and every auditor loses that context.
- **Resist letting enumerate run to completion without review.** The four list files are designed to be eyeballed by a human before `/audit-execute` runs against them. If a list looks incomplete in an area you care about, hand-edit it, re-run `/audit-expand`, or run `/audit-find-blindspots` to surface what's missing.
- **Auditor runs are resumable.** Checkboxes in the list files track progress. Re-running `/audit-execute` picks up from the first unticked item. Interrupt freely.
- **Watch for unanchored findings.** If an auditor reports a gap it couldn't anchor to a sub-property, that's a signal that a sub-property is missing — `/audit-find-blindspots` will surface it as a proposed addition.

## Customization

Every agent prompt lives in `.claude/agents/*.md`. Edit them to tune behavior. The process docs under `docs/` (everything except this file) are loaded by the agents — edits there propagate system-wide. If you have a corpus of past findings or external audit reports, dropping them into `context/docs/` makes them available to enumerators and auditors.
