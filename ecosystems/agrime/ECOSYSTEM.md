# Ecosystem: agrime

**Scope**: everything security-relevant in AGRime's active ZK / post-quantum / cross-chain work: the code in AGRime's forks, the specs and design documents they rely on, and the security-critical dependencies on their paths. The default is broad; narrower audits should declare a narrower Scope in their own ecosystem copy.

**System**: AGRime's working set is centered on post-quantum cryptography and verifiable computation. `pq-ratchets` and `verified-ethereum` explore equivalence between executable EVM bytecode and circuits / proof systems. `linera-protocol` is a protocol implementation with formally specified state transitions. `zetachain`, `protocol-contracts`, and `example-contracts` cover omnichain messaging and EVM contracts. `risc0` supplies a zkVM, `go-quai` a Go blockchain implementation, and `redstone-oracles-monorepo` oracle infrastructure. Adversaries include malicious provers, hostile chain participants, cross-chain message replayers, compromised validators, and callers of public contract entry points.

Activate with `/audit-ecosystem-activate agrime`. This recipe was generated from AGRime's fork list; run `/audit-ecosystem-update agrime` to refresh before a serious audit.

## Code

Cloned into `targets/agrime/`. Forks are prefixed `agrime-`; upstream references are prefixed `upstream-` and exist so parallel implementations can be read in one context.

- `agrime-pq-ratchets/` — AGRime's post-quantum ratchet / equivalence work; upstream `MuncleUscles/pq-ratchets`.
- `agrime-verified-ethereum/` — AGRime's formal conformance work; upstream `MuncleUscles/verified-ethereum`.
- `agrime-linera/` — AGRime's Linera protocol fork; upstream `linera-io/linera-protocol`.
- `agrime-zetachain/` — AGRime's fork of `zeta-chain/app-contracts`.
- `agrime-protocol-contracts/` — AGRime's fork of `zeta-chain/protocol-contracts-evm`.
- `agrime-example-contracts/` — AGRime's fork of `zeta-chain/example-contracts`.
- `agrime-risc0/` — AGRime's RISC Zero zkVM fork.
- `agrime-aleo/` — Aleo / Leo resource list; context only, not executable code.
- `agrime-go-quai/` — AGRime's Quai Network Go implementation fork.
- `redstone-oracles-monorepo/` — oracle contracts and node code.
- `upstream-*/` — upstream references for side-by-side comparison and spec drift checks.

## Specification and design documents

- Each cloned repo's own `README.md`, `SPEC.md`, `docs/`, `spec/`, `book/`, and `*.tex` where present. Start from the repo's own index; do not assume a document exists.
- `verified-ethereum`: theorem statements, trusted-base list, and any Lean model / extraction notes. Normative for conformance audits.
- `pq-ratchets`: policy/version documents (e.g. `ResearchV6`, `Policy v8`, `equivalence-ratchet-v1`) and any checker measurement format. Normative for equivalence audits.
- `linera-protocol`: protocol and RFC documents under the upstream repo. Normative where adopted.
- `zetachain` / `protocol-contracts` / `example-contracts`: ZetaChain protocol docs and contract interface definitions. Normative for cross-chain audits.
- External standards reached through research (e.g. FIPS / draft PQ signatures, EVM Yellow Paper, IETF CFRG drafts) should be downloaded into `specs/` with `doc` lines when an audit needs them.

## Dependencies

- Security-critical Rust crates used by the zkVM and protocol forks are pinned by their lockfiles; use `rust_deps <dir> <crate>...` when a property reaches them.
- Solidity contracts use Foundry or Hardhat dependencies from their own manifests; read the manifest before assuming a version.
- Lean / Coq / Rocq dependencies for formal proofs must be recorded with exact versions in `context/agrime/TARGET.md` — proof irreproducibility is itself a finding class.

## Implementation groups

- `## pq-and-circuits` — `agrime-pq-ratchets`, `agrime-verified-ethereum`, `agrime-risc0`, plus upstreams. Read fork and upstream side by side; divergence is the primary evidence for equivalence bugs.
- `## protocol` — `agrime-linera`, `agrime-go-quai`.
- `## contracts` — `agrime-zetachain`, `agrime-protocol-contracts`, `agrime-example-contracts`, `redstone-oracles-monorepo`.
- `## context-only` — `agrime-aleo`; do not audit as code unless a property pulls it in.

## Skip

- Vendored copies of a dependency that is already cloned at top level.
- Generated proof artifacts, build outputs, and downloaded parameter files unless the property is about their integrity.
- Example/demo contracts unless the user says "yes" to auditing test/example code in `/audit-init`.

## Building and testing

Prefer the command each repo documents. Common entry points:

- Rust workspaces: `cargo test` (with `--locked` when checking pinned behavior).
- Foundry contracts: `forge test`.
- Lean formalizations: the repo's documented `lake` command; record the toolchain version.
- Equivalence checkers: run the checker's own comparison command and keep its measured gas / gate-count output as evidence under `audits/<slug>/poc/`.

If a build fails, record it under **Not fetched** / build notes in `context/agrime/TARGET.md` rather than silently narrowing scope.
