# ecosystems/

Each directory is a checked-in, shareable recipe for everything needed to audit one system:

- `clone.sh` — fetches the code, spec repos, spec documents, and security-critical dependencies under review into `targets/<name>/`. It's safe to re-run, never discards local changes, and exits 1 with a list of anything that failed. It uses the helpers in `scripts/ecosystem-lib.sh`.
- `ECOSYSTEM.md` — what the ecosystem covers (its **Scope**), where its specs are, how its code is grouped, what to skip, and how to build and test it.
- `research.md` — past audits, advisories, and disclosed bugs, dated.

`/audit-ecosystem-new` creates one, `/audit-ecosystem-update` brings one up to date, and `/audit-ecosystem-activate` gets one ready to audit. Built in: `zcash`, `nu8`, and `agrime` (this fork's ZK / post-quantum / cross-chain customization for AGRime). A narrower ecosystem, for audits that only need part of a system, is just another ecosystem with a narrower Scope: create it with `/audit-ecosystem-new`, or copy an existing `clone.sh` and trim it. Review changes with `git diff` before committing.
