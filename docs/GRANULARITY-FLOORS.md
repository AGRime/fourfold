# Granularity Floors

Every enumerator must stop adding items at the granularity floor for its list. Without floors, enumeration would fractally descend into individual bugs and the system would reinvent auditing as a side effect of enumeration — which blows up cost, makes the lists unreadable, and blurs the separation between enumerate and audit stages.

For tree-shaped lists (all four), the floor applies at **every** level: don't add a child node that isn't meaningfully distinct from its parent, and don't descend below the listed floor granularity.

## `security-properties.md` — floor: **mechanism level**

A sub-property names a mechanism by which the system enforces some aspect of the main property. Each sub-property should be specific enough that an auditor can tell whether it holds, but general enough that it is not itself a single bug hypothesis.

Good shape (mechanism-level):
- "<named invariant X> is preserved across all accepted state transitions"
- "All <named class of checks> are present and consistent with the spec"
- "<named construction Y>'s uniqueness / binding / soundness is maintained"
- "Rollback and reconfiguration preserve <invariant Z>"

Too specific (bug-level — **do not add at this level**):
- A claim naming a specific file and line number ("check on line 847 of <file> validates X")
- A claim naming a specific function's specific bug hypothesis ("check in `<fn>` is not bypassed on <codepath>")

Tree structure is allowed when a mechanism has distinct, separately-auditable sub-mechanisms. Don't split a sub-property further than the distinct sub-mechanisms it actually contains.

## `failure-modes.md` — floor: **pattern level**

A failure mode names a general pattern by which some sub-property gets violated. It describes a class of bug, not a specific bug instance.

Good shape (pattern-level):
- "Missing <input-validation-class> check"
- "Non-canonical <encoding-class> accepted"
- "<protocol-transcript> absorbed in wrong order"
- "Integer <overflow/underflow/sign-confusion> in <arithmetic-class>"
- "<state-tracking-structure> not rolled back correctly on reorg"

Too specific (instance-level — **do not add at this level**):
- "Missing <check> at `<file>:<line>`"
- "`<fn>` in `<file>` uses wrong integer type"

Tree structure is allowed when a pattern has distinct variants (e.g. a general "Missing cryptographic input validation" with children naming specific checks that would be missing — cofactor, subgroup-membership, point-at-identity, etc.). Don't create one failure-mode per hypothesized bug instance. One pattern covers many instances.

## `spec-statements.md` — floor: **individual statement / rule / definition**

A spec-statement entry is the verbatim (or near-verbatim) quoted content of a single normative rule, definition, or relevant explanatory passage from the spec or accompanying standards documents. Each entry carries an ID slug so other artifacts can cite it.

Good (statement-level):
- A single "MUST" clause quoted from a standards document.
- A definition of a primitive, quoted from the spec.
- A small block of explanatory prose that clarifies how a rule is supposed to be interpreted.

Too coarse (pointer-level — **do not add at this level**):
- A section name with no extracted content (e.g. "§<number> <section title>" with no quote).
- "Entire <standards document>" with no quoted rules.

Too specific (fragment-level — **do not add at this level**):
- A single equation ripped out of context without its defining preamble.
- A sentence fragment whose meaning depends on the surrounding paragraph.

The list is a **tree**: root = all relevant content for the property, internal nodes = standards documents or spec sections, leaves = individual statements. Leaf entries have a kebab-case ID slug (e.g. `#<short-descriptive-identifier>`) and include the quoted content verbatim.

## `code-locations.md` — floors: **file-level for file entries; function or line-range level for sub-items**

`code-locations.md` is organized file-primary: top-level entries are files, and each file has a sub-list of every relevant thing inside it. The two granularity floors apply at different levels of the tree.

**File-level entries** (top-level bullets under implementation-group headings): a file bullet is `- [ ] <relative path>` with at least one sub-item describing what's relevant in the file. Files with no relevant content do not belong on the list — the `code-auditor` should never audit a file whose relevance isn't explained.

**Sub-item entries** (inside each file): each sub-item is a named unit plus a one-or-two-sentence description. Unit granularity is flexible per item:

Good (function-level when a whole function is the unit):
- "`<FunctionName>()` — one-to-two-sentence description of what this function does that's relevant to the property"

Good (line-range level when a specific block is the unit):
- "`<FunctionName>()` lines <N-M> — description of what the named block does"

Good (type/data-structure level):
- "`<TypeName>` — description of a relevant type, its invariants, and why it matters"

Too thin (**do not add at this level**):
- A sub-item that's just a function name with no description.
- A file entry with no sub-items when the file has relevant content.

Too specific (**do not add at this level**):
- Bare line numbers with no containing unit named.
- Individual statements or expressions extracted from context.

**Cross-implementation comparison** is done at audit time, not enumeration time. Parallel implementations of the same logical rule live under different file entries (e.g. a given rule's implementation in two independent implementations plus a shared crate). The `code-auditor` brings them into shared context at audit time by reading the parallel files. Clustering at enumeration time was a recall-hurting complication that slowed the enumerator down for too little benefit.

**Top-level `##` headings** group by implementation group, as named in `TARGET.md` (e.g. one per independent implementation plus `shared`, or one per crate or component). They do not carry checkboxes — they are organizational only, and the audit does not dispatch on them.

## What to do with out-of-floor items

If an enumerator catches itself about to add an item below its floor, it should either:

1. Group it under an existing parent that's at the floor — a specific instance of a pattern is covered by that pattern's entry, which the auditor will look for system-wide.
2. Omit it entirely — the auditor will find the specific instance by applying the pattern-level failure mode against `code-locations.md`.

The finalize pass at the end of `/audit-expand` checks every list for items that slipped below the floor and moves them to `dropped.md` with a one-line reason, preserving the item's text so the user can review.
