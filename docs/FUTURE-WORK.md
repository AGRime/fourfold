# Future Work

Ideas worth pursuing once we've gathered enough evidence about which frictions are persistent.

---

## Tools follow agents, not the other way around

When a class of work is consistently friction-y for agents — repeatedly searching for callers of a function, repeatedly resolving spec section → file mappings, repeatedly looking up which files implement a given sub-property — build a tool for it instead of having every agent reinvent the search.

**Candidates today (premature, but worth tracking):**

- A "find-callers" tool that goes beyond grep — uses the language server or a proper AST so it doesn't miss method dispatch through traits / interfaces.
- A "find-implementers-of-this-spec-rule" helper that resolves a spec section reference to the file:line locations the framework's enumerators identified as implementing it.
- A "show me the code-locations entries that touch this file" lookup, so an auditor reading a file can quickly see which sub-items the enumerators carved it into.
- A spec-section navigator that resolves "ZIP-225 §6.4" to the actual passage without the agent re-reading the spec from scratch.

**Why this is filed as future work, not done now:** we don't yet have enough audit runs to know which frictions are persistent vs. one-offs. Premature tooling locks in the wrong abstractions. Once a friction has shown up in 3+ audits, build the tool.

**Trigger for revisiting:** when an auditor's run log or pushback explicitly says "I spent a lot of time doing X" and the same X has appeared in earlier runs.
