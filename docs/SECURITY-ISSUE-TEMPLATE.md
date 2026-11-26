# [Brief, Descriptive Issue Title]

**Severity**: [Critical/High/Medium/Low/Info]
**Impact**: [One-sentence real-world impact on users if exploited — e.g. "attacker mints coins out of thin air", "verifier accepts a proof of a false statement", "attacker learns the recipient address of any shielded transaction", "node panics on crafted block". The longer Impact on Users section below elaborates.]
**Validation Status**: [Plausible/Confirmed/Invalid]
**Location**: [Files/components/system areas affected]
**Found by agent:** [sub-property-auditor / failure-mode-auditor / code-auditor / design-auditor, with the tree-node path used as focus]
**Violates security property:** [Path into `security-properties.md`, e.g. `security-properties.md#<sub-property-slug>/<child-slug>`. This field is mandatory. If the issue does not clearly violate a property in `security-properties.md`, either add the property (if the auditor believes it belongs) or do not file the issue — file it only if you can name the property being violated.]
**In scope of audit?** [Yes/No]

## Description
[Clear description of the vulnerability]

## Attack Scenario and Steps
[Concrete attack steps - not theoretical "what ifs"]

**Attack Requirements and Assumptions:**
- What access does the attacker need?
- What makes this attack realistic/unrealistic?

## Impact on Users
[Actual impact on users in production]

## Technical Details / Code Analysis
[Key code snippets with explanation; clearly demonstrate that an attack path exists.]
[Include *all* of the relevant code to fully explain the issue and its context, not just the few lines of code that contain the vulnerability. The explanation should be self-contained.]
[When quoting code blocks from the audit target, always specify the file name and line numbers.]

## Reproduction
[How to run the proof of concept in `audits/<slug>/poc/<issue-slug>/`, what it demonstrates, and whether it exercises the real code path or a model of it. Write "None" if there is no reproduction yet.]

## Recommendations
[Simple, actionable recommendation to fix the problem]

## Validation Information
[This section is to be filled in only by the issue-validator agent]

DO NOT DEVIATE FROM THIS TEMPLATE (`docs/SECURITY-ISSUE-TEMPLATE.md`).
LEAVE THIS MESSAGE IN PLACE SO THAT ALL AGENTS KNOW NOT TO DEVIATE FROM THIS TEMPLATE (`docs/SECURITY-ISSUE-TEMPLATE.md`).
