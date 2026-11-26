# context/

Supplementary material that helps auditors but isn't audited itself, one directory per ecosystem:

- `<ecosystem>/TARGET.md` — what's actually checked out under `targets/<ecosystem>/`: the ecosystem's description plus commits, dependency versions, build and test results, and anything not fetched. Every agent reads it. Edit it freely.
- `<ecosystem>/docs/` — past audit reports, advisories, and other write-ups, with a `.txt` beside each PDF.
- `<ecosystem>/research.md` — only for a target with no ecosystem. An ecosystem keeps its research in `ecosystems/<name>/research.md` so it can be shared.

Written by `/audit-ecosystem-activate` and `/audit-context`. Everything here except this file is ignored by git, since it may describe private code.
