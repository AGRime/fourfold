# context/

Written by `/audit-context` and shared by every audit in this checkout:

- `TARGET.md` — what the target is, where its specification and design documents live, its security-critical dependencies and their versions, how its code is grouped, and how to build and test it. Every agent reads it. Edit it freely.
- `research.md` — past audits and known vulnerabilities in the target and its dependencies, with links.
- `docs/` — papers, RFCs, standards, and audit reports fetched from outside `targets/`, with a `.txt` conversion beside each PDF.

Everything here except this file is ignored by git: it may describe private code. Remove the `/context/*` lines from `.gitignore` to version it in a private fork.
