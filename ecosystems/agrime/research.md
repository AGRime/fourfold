# Research: agrime

Initial research is not yet done. Run `/audit-ecosystem-update agrime` before a real audit; it should fill the sections below with dated entries.

## Prior audits and disclosed bugs

- No AGRime-specific audit index has been compiled yet.
- Related precedent: the earlier Zcash-only version of fourfold found the Orchard counterfeiting vulnerability (Shielded Labs). Useful as a calibration example for circuit-constraint and nullifier-binding bugs, but not evidence about these repos.

## Advisories and known-bug sources to check

- GitHub Security Advisories and released patch notes for each upstream listed in `clone.sh`.
- Commit history between each AGRime fork and its upstream: local patches are the highest-value place to look first.
- ZetaChain / Linera / RISC Zero / Quai / RedStone documentation changelogs and audit reports.
- PQ signature draft errata and CFRG mailing-list discussions when a property touches signature schemes.

## Version notes

- Record fork ↔ upstream divergence with commit hashes in `context/agrime/TARGET.md` during activation.
- Record Lean / Rust / Solidity toolchain versions there as well; proof irreproducibility is a finding class for this ecosystem.
