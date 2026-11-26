# Ecosystem: zcash

**Scope**: everything security-relevant to Zcash.

**System**: Zcash, a privacy-preserving cryptocurrency. Consensus is enforced by two independent full-node implementations (zcashd in C++, Zebra in Rust) that share several Rust crates for the shielded protocols (Sapling, Orchard) and their proof systems (Groth16 via bellman, Halo 2). Wallets and light clients build on `librustzcash`. Adversaries include anyone who can submit transactions or blocks, miners, peers on the P2P network, and holders of viewing keys.

Converted from the original Zcash clone script and not yet re-checked against upstream. `/audit-ecosystem-update zcash` brings it up to date.

## Code
- `zcash/` — zcashd, the C++ full node (consensus rules in `src/main.cpp`, `src/consensus/`, script interpreter, mempool, P2P).
- `zebra/` — Zebra, the Rust full node (`zebra-consensus`, `zebra-chain`, `zebra-state`, `zebra-network`).
- `librustzcash/` — shared Rust crates (`zcash_primitives`, `zcash_proofs`, `zcash_client_backend`, ...).
- `orchard/`, `sapling-crypto/` — shielded protocol implementations, including the Orchard circuit.
- `halo2/`, `bellman/` — proof systems; `halo2_gadgets` holds the circuit gadgets Orchard uses.
- `pasta_curves/`, `bls12_381/`, `jubjub/`, `ff/`, `group/` — curve and field arithmetic.
- `reddsa/`, `redjubjub/`, `ed25519-zebra/`, `frost/` — signature schemes.
- Wallets, light-client infrastructure, and trusted-setup code as cloned by the script.

## Specification and design documents
- `zips/protocol/protocol.tex` — the Zcash protocol specification. Normative.
- `zips/zips/` — Zcash Improvement Proposals. Normative where adopted; each ZIP is a short, self-contained unit.
- `orchard/book/src/` — Orchard design (keys, actions, commitments, nullifiers, circuit, gadgets). Informative but de facto authoritative for circuit-level detail the protocol spec does not repeat.
- `halo2/book/src/` — Halo 2 design (IPA, lookup, permutation and vanishing arguments, gadget constraint programs and soundness arguments). Same status as the Orchard book.
- `pasta_curves/book/src/` — Pallas/Vesta curve design. Informative.
- `zebra/book/src/`, `zcash/doc/book/src/` — implementation books; design rationale for how each node interprets spec rules. Informative.
- Other component books may be present (e.g. `frost/book/src/`). Start each book from its `SUMMARY.md`.

## Dependencies
The security-critical Rust crates (curves, proof systems, signatures, note encryption) are cloned above as repos at their default branches, not at the versions zcashd and Zebra pin. `/audit-ecosystem-update zcash` should add `rust_deps` lines so the pinned versions are fetched too.

## Implementation groups
- `## zcashd` and `## zebra` — two independent implementations of the same consensus rules. Compare them side by side; divergence on the same input is a chain-split candidate.
- `## shared` — Rust crates both nodes use (librustzcash, orchard, sapling-crypto, halo2, bellman, curve and signature crates).
- `## wallets` and `## setup/MPC` when the property reaches them.

## Skip
- `hhanh00-*`, `adityapk00-*` — maintainer forks pinned by third-party wallets. In scope only for an audit of those wallets.
- `zcash_script/libzcash_script/depend/zcash/` — vendored copy of zcashd.
- Duplicate book copies under fork or vendored paths.

## Building and testing
- Rust crates: `cargo test` in the crate's repo (e.g. `cargo test` in `orchard`, or `cargo test -p zcash_primitives` in `librustzcash`). Circuit hypotheses can be checked quickly with `halo2_proofs::dev::MockProver`.
- Zebra: `cargo test -p zebra-consensus` (and other workspace crates) in `zebra`.
- zcashd: `./zcutil/build.sh` in `zcash`. Slow; prefer reasoning plus the Rust implementations for quick checks.
