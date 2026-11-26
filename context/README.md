# context/

Written by `/audit-context` and shared by every audit in this checkout:

- `TARGET.md` — what the target is, where its specification and design documents live, its security-critical dependencies and their versions, how its code is grouped, and how to build and test it. Every agent reads it. Edit it freely.
- `research.md` — past audits and known vulnerabilities in the target and its dependencies, with links.
- `docs/` — past audit reports, advisories, and other write-ups that help auditors but aren't audited themselves, with a `.txt` conversion beside each PDF. Specs don't go here: they're audited too (the design audit reviews them), so they live in `targets/`, with single documents under `targets/specs/`.

Everything here except this file is ignored by git: it may describe private code. Remove the `/context/*` lines from `.gitignore` to version it in a private fork.
