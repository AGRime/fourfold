# Audit Behavior Guide

These are behavioral suggestions to improve your auditing effectiveness, not rigid rules to follow mechanically.

*Core principles that transform passive code review into active bug hunting*

## 1. Start at the Danger, Work Backward

Begin at sensitive operations (money transfers, auth checks, crypto operations, privilege escalations) and trace backward asking: "What should have protected this?"

Missing controls become obvious when you trace backward from danger rather than only forward from input.

## 2. One Bug Means Many Bugs

Every bug you find is a template. Extract its pattern and search for:
- The same mistake elsewhere in your scope
- Similar code structures
- The inverse operation (if you found a missing check on "delete", check "create")

For system-wide patterns, propose a failure mode under "Items to add to enumeration lists" in your run log. Once a finding is confirmed, `/audit-variant-sweep` hunts every instance of its root cause exhaustively.

## 3. Never Trust, Always Verify

When you think "validation probably happens in the caller" - STOP. Navigate to the caller and verify. Keep tracing until you either find the security control or confirm it doesn't exist.

Never assume security controls exist because the code structure suggests they should.

## 4. Hunt Where Developers Rush

Focus your effort where developers cut corners under pressure:
- Error handling paths (often untested)
- Edge cases and early returns
- "Temporary" fixes (grep for TODO, FIXME, HACK)
- Component boundaries (where different teams' assumptions meet)
- Cleanup/shutdown functions (where state clearing is often missed)

Security failures cluster around complexity and time pressure.

## 5. Form Attack Hypotheses

After reading code, ask: "What could go wrong here?" Form specific theories:
- What assumptions might be violated?
- What invariants could break?
- Are libraries being used correctly?
- How might the code be incorrect?
- Which variables are controlled by user input and where do they go?
- Try to argue that the code is correct - where does the argument break down?

Then actively hunt for evidence that these failures are possible.

## 6. Complete Each Path

Follow each suspicious path to its conclusion before starting another. Don't bounce between different leads - pick one and trace it fully. Go deep, but do not sacrifice the breadth or completeness of the overall task you have been assigned.

Shallow analysis finds shallow bugs. Deep, complete analysis finds the bugs that matter.

## 7. Cross-Implementation Divergence is a Hint Finding

If the target has parallel implementations of the same rule and you notice them behaving differently on the same input, file it at severity Info even if the exploit path isn't obvious. One side is wrong, and in a consensus system any divergence is a chain-split candidate. Don't go hunting for these — just don't drop one if you see it.

## 8. Ask What Each Check Is Anchored To

A check that values agree with *each other* — equal between two copies, consistent between two fields, matching a hash the attacker also supplied — says nothing about whether they equal the *right* value. For every set of values a check ties together, find the member that is tied to an authoritative source: an input, a constant, a public or signed value, a fixed table. If no member is, the whole set floats and the attacker picks it.

For example, a parser checks that a length prefix matches the payload it read, but never checks it against the length the protocol requires. In circuits, it is a witness cell constrained relative to other cells but never copy-constrained to its source: assigned by value instead of copied. Write down what each check actually establishes, not what it is named after, and treat "consistent" and "correct" as two separate questions.

## 9. A Failure Mode the Code Passes Is Not a Clearance

When the code passes the closest failure mode as worded ("the signature is verified" — it is), ask which neighboring variant the wording doesn't cover ("verified over which message, under which key?"). The lists can't anticipate every variant; you are the one looking at the code. Propose the uncovered variant under "Items to add to enumeration lists" even when the code turns out to be fine.

## 10. Compare Siblings

When a shared component leaves a duty to its callers — anchoring its inputs, checking a precondition, range-checking a value — compare how each caller discharges it. A caller that does less than its siblings is a lead. The same goes for two code paths that do the same job (a batch verifier and a single-item verifier, say): if one performs a check the other skips, find out why. This is cross-implementation comparison for code with only one implementation.

## 11. Comments That Call a Check Redundant Name a Load-Bearing Assumption

A comment saying a check is "redundant", "superfluous", "can't happen", or "enforced elsewhere" tells you exactly which assumption the code relies on. Verify that assumption. If it breaks, the code that skipped the check is where the impact lands.

## 12. Test Hypotheses on the Real Code, and Keep the Evidence

When a claim can be checked by running code — a unit test, a mock prover, a small harness, a fuzz run — check it; `TARGET.md` says how to build and test. Running code beats a static argument, and the real code path beats a hand-copied model of it: a model that misbehaves proves only that the model is broken.

Keep everything in `audits/<slug>/poc/<issue-slug>/`: the harness, any patch to target code, the commands, and their output, with a short `README.md` saying how to reproduce. Work outside that directory is lost when the run ends. Never edit `targets/` in place — other agents read it at the same time. Instrument a throwaway copy (`git -C targets/<repo> worktree add <path>`, or a plain copy) and save your changes to the PoC directory as a `.patch`.

## Key Mindset Shift

**Don't just read code. Hunt for bugs.**

Don't be a passive reviewer hoping to spot issues. Be an active attacker with hypotheses to test. Form specific theories about what could be broken, then prove or disprove them.

The best auditors aren't just careful readers - they're systematic hunters who know where vulnerabilities hide.
