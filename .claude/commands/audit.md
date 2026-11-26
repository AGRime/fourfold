---
description: Run a full audit start-to-finish with no further human input. Argument is a free-form description of the property to audit.
---

Run a complete audit of the property described in `$ARGUMENTS`, from seeding through validation, with no further human input. This is the unattended mode — every stage runs sequentially, and any decision normally prompted of a human (slug, scope questions, seed examples) is decided by you.

If `$ARGUMENTS` is empty, stop and ask the user to include a property description.

## Before starting

If `context/TARGET.md` is missing, or `targets/` has changed since it was written, follow `.claude/commands/audit-context.md` first, unattended, passing it anything in `$ARGUMENTS` that says what to audit (a repo URL, a project name). Then read `context/TARGET.md`. If it describes several systems, use the one `$ARGUMENTS` names (or the only plausible one) and name it in the property's Scope.

## Step 0: Parse the input

`$ARGUMENTS` is a free-form description. Extract:

1. **A slug.** Kebab-case, 2–4 words, derived from the property name.
2. **The main property paragraph.** One paragraph stating what must hold, what's in scope, what's out of scope. Write it yourself from the user's description. Include explicit exclusions — the user's input is often under-scoped, so name at least 2–3 things that are adjacent-but-out-of-scope to prevent downstream drift.
3. **Seed examples.** 5 concrete pattern-level bug/attack examples derived from the user's description or inferred from the property class.

State the slug, property paragraph, and seed examples briefly to the user as one-shot narration — no waiting for input, you proceed immediately after.

## Step 1: Refuse to overwrite

If `audits/<slug>/` already exists, stop and tell the user.

## Step 2: Seed the audit directory

Create the standard structure (follows `/audit-init` output but non-interactively):

- `audits/<slug>/security-properties.md` — property paragraph at top, `## Sub-properties` header, empty sub-property tree (`properties-enumerator` will populate it during Step 3).
- `audits/<slug>/failure-modes.md` — `# Failure Modes` header, the 5 seed examples as top-level checkbox items.
- `audits/<slug>/spec-statements.md` — `# Spec Statements` header, empty.
- `audits/<slug>/code-locations.md` — `# Code Locations` header, empty.
- `audits/<slug>/dropped.md` — `# Dropped Items` header with the usual note.
- Directories: `issues/{plausible,confirmed,invalid}/`, `runs/{sub-properties,failure-modes,code-locations,spec-statements,organizer}/`.

Read `docs/AUDIT-PROCESS.md` and `docs/GRANULARITY-FLOORS.md` before starting so the seeded failure modes land at the correct granularity.

## Step 3: Expand

Run the expansion loop identical to `/audit-expand`:

For each round up to 3 rounds:

1. Record current item counts.
2. Dispatch enumerators in order, sequentially:
   - `spec-statements-enumerator`
   - `properties-enumerator`
   - `code-locations-enumerator`
   - `failure-modes-enumerator`
3. Dispatch `organizer` to reorganize.
4. Recount. If total new items < 3, stop.
5. Otherwise continue (unless this was round 3).

Then run the finalize pass: dispatch each of the four enumerators in **finalize** mode, **sequentially, not in parallel** (all four append to the same `dropped.md` file; parallel writes would race), to move out-of-scope or below-floor items to `dropped.md`.

Report item counts and any flagged blind spots. Continue without waiting.

## Step 4: Execute

Become the coordinator and walk all four lists by dynamic priority (same loop as `/audit-execute`):

Repeat until no unchecked nodes remain:

1. Re-read the four list files.
2. Pick the single highest-priority unchecked node across all four trees. Priority = severity × likelihood × 1/cost.
3. Dispatch the matching auditor:
   - `security-properties.md` → `sub-property-auditor`
   - `failure-modes.md` → `failure-mode-auditor`
   - `code-locations.md` → `code-auditor`
   - `spec-statements.md` → `design-auditor` (internal nodes and root by default; leaves only for high-risk statements)
4. Tick the checkbox.
5. One-sentence user update, then loop.

You may dispatch several in parallel for genuinely-independent nodes. Default sequential.

If an auditor reports unanchored findings, note them for Step 6 but don't stop execution.

## Step 5: Validate

For each file in `audits/<slug>/issues/plausible/`, dispatch `issue-validator` with the issue file path. Run sequentially (validators sometimes spot duplicates across issues).

## Step 6: Summary

Report:

- Slug and path to audit directory.
- Final item counts per list.
- Number of confirmed issues (with titles), number of invalid issues.
- Unanchored findings flagged during execution that the user may want to consider for a follow-up enumeration round.
- Concerns enumerators raised about the property paragraph.
- Top-line recommendation: which confirmed issues look most severe; which deserve a `/audit-variant-sweep`; whether the user should run a follow-up `/audit-find-blindspots` pass or hand-edit a list.

## Notes

- No human input is expected at any point after the initial invocation. If a sub-agent returns with a question or error, interpret it as best you can and continue; don't prompt unless genuinely blocked.
- The run may be expensive. User knows.
- Per-stage narration is brief — one or two sentences per stage boundary.
- `/audit` is not resumable: re-running after interruption will refuse to overwrite. To resume, use the individual `/audit-expand`, `/audit-execute`, or `/audit-validate` commands, which are designed to pick up from partial state.
