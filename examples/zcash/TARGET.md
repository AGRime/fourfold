# Target

**System**: Zcash, a privacy-preserving cryptocurrency. Consensus is enforced by two independent full-node implementations (zcashd in C++, Zebra in Rust) that share several Rust crates for the shielded protocols (Sapling, Orchard) and their proof systems (Groth16 via bellman, Halo 2). Wallets and light clients build on `librustzcash`. Adversaries include anyone who can submit transactions or blocks, miners, peers on the P2P network, and holders of viewing keys.

A starting point for `examples/zcash/clone-repos.sh`. Copy it to `context/TARGET.md`, or let `/audit-context` start from it: it checks this against `targets/` and adds dependency versions, research, and build results.

## Code
- `targets/zcash/` — zcashd, the C++ full node (consensus rules in `src/main.cpp`, `src/consensus/`, script interpreter, mempool, P2P).
- `targets/zebra/` — Zebra, the Rust full node (`zebra-consensus`, `zebra-chain`, `zebra-state`, `zebra-network`).
- `targets/librustzcash/` — shared Rust crates (`zcash_primitives`, `zcash_proofs`, `zcash_client_backend`, ...).
- `targets/orchard/`, `targets/sapling-crypto/` — shielded protocol implementations, including the Orchard circuit.
- `targets/halo2/`, `targets/bellman/` — proof systems; `halo2_gadgets` holds the circuit gadgets Orchard uses.
- `targets/pasta_curves/`, `targets/bls12_381/`, `targets/jubjub/`, `targets/ff/`, `targets/group/` — curve and field arithmetic.
- `targets/reddsa/`, `targets/redjubjub/`, `targets/ed25519-zebra/`, `targets/frost/` — signature schemes.
- Wallets, light-client infrastructure, and trusted-setup code as cloned by the script.

## Specification and design documents
- `targets/zips/protocol/protocol.tex` — the Zcash protocol specification. Normative.
- `targets/zips/zips/` — Zcash Improvement Proposals. Normative where adopted; each ZIP is a short, self-contained unit.
- `targets/orchard/book/src/` — Orchard design (keys, actions, commitments, nullifiers, circuit, gadgets). Informative but de facto authoritative for circuit-level detail the protocol spec does not repeat.
- `targets/halo2/book/src/` — Halo 2 design (IPA, lookup, permutation and vanishing arguments, gadget constraint programs and soundness arguments). Same status as the Orchard book.
- `targets/pasta_curves/book/src/` — Pallas/Vesta curve design. Informative.
- `targets/zebra/book/src/`, `targets/zcash/doc/book/src/` — implementation books; design rationale for how each node interprets spec rules. Informative.
- Other component books may be present (e.g. `targets/frost/book/src/`). Start each book from its `SUMMARY.md`.

## Implementation groups
- `## zcashd` and `## zebra` — two independent implementations of the same consensus rules. Compare them side by side; divergence on the same input is a chain-split candidate.
- `## shared` — Rust crates both nodes use (librustzcash, orchard, sapling-crypto, halo2, bellman, curve and signature crates).
- `## wallets` and `## setup/MPC` when the property reaches them.

## Skip
- `targets/hhanh00-*`, `targets/adityapk00-*` — maintainer forks pinned by third-party wallets. In scope only for an audit of those wallets.
- `targets/zcash_script/libzcash_script/depend/zcash/` — vendored copy of zcashd.
- Duplicate book copies under fork or vendored paths.

## Building and testing
- Rust crates: `cargo test` in the crate's repo (e.g. `cargo test` in `targets/orchard`, or `cargo test -p zcash_primitives` in `targets/librustzcash`). Circuit hypotheses can be checked quickly with `halo2_proofs::dev::MockProver`.
- Zebra: `cargo test -p zebra-consensus` (and other workspace crates) in `targets/zebra`.
- zcashd: `./zcutil/build.sh` in `targets/zcash`. Slow; prefer reasoning plus the Rust implementations for quick checks.
