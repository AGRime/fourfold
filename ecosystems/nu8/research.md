# Research: nu8

Searched 2026-12-10; refreshed the same day at activation (OSV over every fetched dependency; nothing else was newer than the first search). NU8's ZIPs were written between 2026-12-04 and 2026-12-07, so there is very little outside review yet. Entries marked *self-reported* come from the projects' own repos and have not been independently confirmed.

## Audit and review status

- **No independent audit of Bonsai or of NU8 exists.** ZIP 273 says Bonsai "has had no independent security review yet" and makes deployment depend on one; ZIP 274 says deployment is "pending an external audit"; the `bonsai` README says the BLAKE2s parent hash, personalized message digest, randomizer, derived siblings, WOTS digit hash and revised parameter block "require review". `bonsai/docs/security.md` states that no security bound is computed for these parameters, 20-byte nodes or this BLAKE2 instantiation, and that the open Lean work (bonsai PRs #5, #7) models an earlier 7,860-byte construction and does not prove unforgeability.
- **Review of ZIP 274 by Daira-Emma Hopwood** — https://github.com/zcash/zips/issues/1533 (2026-12-09, open). "I found no critical defects." Seven "important" items, including: a stale 128-byte input size for the digit hash (actual 104); the list of departures from SLH-DSA undercounts the real changes; the 160-bit target exceeds the 128-bit bound a 32-byte signed digest imposes; a lowercase "may" that should forbid shared keys; the digit hash shares address type and words with chain 0's first step, so separation rests on personalization alone; random-oracle wording. Bug classes: security-argument gaps, domain separation, normative wording. Response: zips#1537 (`specs/zip-0274.pr1537-review-fixes.md`), open; no per-finding mapping.
- **"Audit ZIP 274 #1520"** — https://github.com/zcash/zips/issues/1538 (2026-12-09, open, opened by `phillw`; authorship and method unverified, treat as unconfirmed). "No break. 0 critical, 0 high, 4 medium, 6 low, 2 observation." Mediums: a non-minimal counter yields a valid signature (signature malleability / canonicality); a regular-profile key signed unpruned or out of slice still verifies and burns upper one-time keys; the regular signer's budget MUST NOT has no counting mechanism; security coverage claimed in the ZIP is marked open in `docs/security.md`. A later comment adds: the cache check covers only the top tree, so a corrupted cached sibling can yield a forgery (fault-attack class); and a security estimate that prices the wrong attack. The author withdrew two lows. No fix recorded.

## Findings from the implementers' own fuzzing (self-reported)

`pq-fuzz/docs/findings/README.md` (campaign `pq-fuzz-20261206-run1`, about 2.1 billion executions, 38 targets) is the index; each entry names a pinned commit and a reproducer. Read it in full. It tested **earlier pins** (Bonsai 0.3.0 and the SHA-2 predecessor, Common `v7.0.0-alpha.4`), so each item needs re-checking against current code. Highlights by bug class:

- **Hidden value flow on a hardware signer** — `FF-FW-03` (critical): Keystone's trusted review screen was built from legacy and PQ outputs only while the fee included the Ironwood value balance, allowing a hidden shielding drain. Partly fixed in `7cf1c99` per the index.
- **Secret retention** — `FF-LEDGER-PR28-01` (high): copies of `SK.seed` and `SK.prf` survive `Key::drop` in enum padding; `-02`, `-03`, `-04`: WOTS/FORS bytes left unwiped on abort, finish and drop in the Ledger signer.
- **Codec / version gating** — `FF-COMMON-01` (high): `read_v6_bundle` omitted the bundle-version check and accepted a v6/v7 Orchard bundle under a pre-NU6.3 branch ID. `FF-COMMON-08` (low): Common accepts a v7 coinbase `blockHeight` above 2^31-1 that Zakura rejects at parse time (parser differential).
- **Signer checks transaction rules too late** — `FF-COMMON-02` (high): the PCZT checked signer displayed a fee without running the v7 transaction rules, so a hostile host could spoof the fee and obtain a signature. `FF-COMMON-05` (high): signatures written in place before later inputs are verified. `FF-COMMON-03`, `-04` (medium): duplicate prevout across PQ and legacy inputs; key-origin range check only on the wire parser.
- **Non-canonical signatures accepted** — `FF-COMMON-06` (high): `bonsai::verify()` called without `is_canonical()`; Common then pinned `zpq-blake2-160` 0.3.0, which lacks it. `FF-BONSAI-01` (fixed in `7cc87e8`): release check now enforces smallest counters.
- **Signing-budget and settlement state** — `FF-WL-01` (high): deleting and re-importing an account resets `signatures_charged` to zero. `FF-WL-02`, `-03`, `-05` (high): settlement does not follow parent links to the tip, `highest_settled` never resets on reorg, and scanned height is written before blocks are scanned, so a malicious server can falsely settle keys or freeze discovery (fund loss on restore). `FF-WL-04` (medium): seed length not validated.
- **Firmware accounting** — `FF-FW-01` (high): the Keystone signer skipped verifying pre-existing PQ signatures and burned a signing unit; `FF-FW-02` (medium): reply-size bound off by two bytes per input.
- **Address encoding** — `FF-COMMON-07` (medium): UFVK/UIVK construction accepts malformed known-typecode items and emits undecodable Bech32m.
- **Fault handling in Bonsai signing** — `FF-BONSAI-02`, `-03` (fixed at `6747f4c`), `-04` (medium, prepared hash states omitted from the key-material digest; fix deferred with bonsai#23).
- The index also lists "confirmed pre-existing / shipping gaps" in Common, Wallet-Libraries, Bonsai and firmware (exit reserve unimplemented, non-atomic multi-input budget reservation, Ledger early streaming, a layer-1 tree-grafting path). Fix PRs named there: `zakura-core/common#852`, `zakura-core/wallet-libraries#489`, `valargroup/bonsai#57`, `valargroup/zips#52`.

## Known vulnerabilities in the implementations

- **Zebra security advisories** — https://github.com/ZcashFoundation/zebra/security/advisories (40 published 2026-05-29 to 2026-12-10). Not NU8-specific, but they show where Zebra has broken and several touch code NU8 extends:
  - GHSA-2prc-cj5x-4443 (critical, 2026-06-01) "P2SH Sigop Undercount Not Correctly Fixed" — sigop counting; NU8 adds PQ sigop counting.
  - GHSA-423j-2vj4-j5x4 (medium, 2026-11-17) mempool dispatches transactions above the standard sigop limit to script verification.
  - GHSA-jq45-ghw5-v37x (high, 2026-10-22) transparent script verification failures never scored.
  - GHSA-j4cw-58mj-7w6v (high, 2026-10-22) uncached ZIP 244 transparent sighash digests let one invalid transaction occupy the verifier pool — verification-cost DoS; NU8 adds new digests and 7,812-byte signature checks.
  - GHSA-h5rr-8pqv-grp9 (high, 2026-09-25) a v6 transaction with a pre-NU6.3 branch ID crashes zebrad — version/branch gating, the same class as `FF-COMMON-01`.
  - GHSA-2p4c-3q4q-p463 (high, 2026-08-17) uncapped shielded verification cost for peer-pushed v6 transactions.
  - GHSA-64rh-c68m-hq57 (high, 2026-12-10) many transactions with invalid Orchard or Ironwood proofs overflow a verifier thread's stack.
  - GHSA-4g24-549m-hp75 (medium), GHSA-7jp4-mq53-4cvq (high) quadratic work in transparent value and coinbase-maturity checks.
  - GHSA-ww9q-8r59-xv46 (critical, 2026-06-15) missing copy constraint in `halo2_gadgets` variable-base scalar multiplication broke Orchard Action circuit soundness — not NU8, but the shielded bundles ride in v7.
  - The rest are P2P and sync denial-of-service and peer-scoring bugs (checkpoint sync halts, block withholding, ban evasion).
  - Fix versions were not checked per advisory; read each one.
- **librustzcash** — GHSA-4q7w-cx94-55pc (low, 2026-11-18) "sighash computation has quadratic complexity". Bug class: verification-cost DoS in digest code that ZIP 248 reworks.
- **zcash_script, bonsai, zakura, zakura-common, orchard** — no published GitHub security advisories.
- **OSV** (crates.io; all 332 crate versions in `deps/` queried at activation, 2026-12-10 and 2026-12-11). Four advisories match; none is in Bonsai, the script interpreter, the v7 codec or the shielded cryptography. Every other version, including `zpq-blake2-160` 0.4.0-rc.2, `blake2`, `blake2b_simd`, `sha2`, `secp256k1`, `secp256k1-sys`, `zcash_script`, the `zcash_*` and `zakura-*` crates, `orchard`, `sapling-crypto`, `halo2_proofs`, `reddsa`, `bellman` and the Ledger SDK crates, returned nothing.
  - RUSTSEC-2026-0385, `ctutils` before 0.4.4 — `Choice` mask generation and `u128` comparisons can compile to branches on secret values. Bug class: constant-time violation (side channel). Affected versions in `deps/`: 0.4.2 (locked by `librustzcash`, `zcash_script`, `zallet-nu8`) and 0.4.3 (`zakura-wallet-libs`, `zodl-wallet-libs`, `zingod-nu8`). Fixed in 0.4.4. Which secret-handling code reaches it was not traced.
  - RUSTSEC-2026-0620, `curve25519-dalek` 1.1.0 to 5.0.0 — the AVX-512 backend computes wrong scalar multiplications on attacker-chosen points. Bug class: arithmetic bug in a SIMD backend; only builds with AVX-512 enabled. Affected: 4.1.3 (`zakura`, `librustzcash`, the wallet libraries, `zallet-nu8`) and 5.0.0 (`zingod-nu8`). Fixed in 5.1.0. Not a primitive any NU8 rule names; which code reaches it was not traced.
  - RUSTSEC-2026-0097 / GHSA-cq8v-f236-94qc (low), `rand` 0.9.0 to 0.9.2 — unsound only when a custom logger calls `rand::rng()` during a reseed. Affected: 0.9.2 (`librustzcash`). Fixed in 0.9.3.
  - GHSA-7gcf-g7xr-8hxj (moderate), `serde_with` 2.3.0 to 3.20.x — `KeyValueMap` serialization panics on empty entries. Bug class: panic on attacker-shaped data. Affected: 3.16.0 (`librustzcash`). Fixed in 3.21.0.

## Implementation facts found after the first search

- The Ledger app (`app-zcash/src/bonsai/`) re-implements Bonsai and BLAKE2 rather than using `zpq-blake2-160`; no review or differential test of it against the reference crate was found apart from `pq-fuzz`'s firmware harnesses.
- Keystone's firmware locks both `zpq-blake2-160` 0.4.0-rc.2 and the SHA-2 predecessor `zpq-sha2-160` 0.2.0, and compiles against Valar's librustzcash fork rather than upstream.
- (2026-12-11) ZIP 274 cites Bonsai at `a501c23` as its "specification and reference implementation". That commit is on an unmerged branch (`roman/mac/claude/bonsai-personalized-message-hash`), not `main`, though its verifier files and parameter block match `main`'s. The draft that introduced the signer release rule, valargroup/zips#35, was closed without merging. zakura-common #830 (closed PQ body opcode table) was also closed unmerged, while #822 and #829 were merged.

## Bugs and attacks in sibling systems (failure-mode hints)

All are cited by ZIP 274 and fetched into `specs/`:

- Perlner, Kelsey, Cooper, "Breaking Category Five SPHINCS+ with SHA-256" — https://eprint.iacr.org/2022/1061 — forgery through internal-state collisions when the hash's chaining state is narrower than the claimed security. Class: hash instantiation weaker than the generic proof assumes. Bonsai truncates to 160 bits and changes the hash to BLAKE2.
- Castelnovi, Martinelli, Prest, "Grafting Trees" — https://eprint.iacr.org/2018/102 — a single fault during signing lets an attacker graft a forged subtree. Class: fault attack; relevant to hardware signers and to cached tree nodes. Genêt — https://eprint.iacr.org/2023/042 — countermeasures and their limits.
- Hülsing, Rijneveld, Song — https://eprint.iacr.org/2015/1256 — multi-target attacks when hash calls are not individually addressed. Class: domain separation and tweak uniqueness.
- Cremers et al., BUFF — https://eprint.iacr.org/2020/1525 — exclusive ownership, message-bound signatures, non-resignability. ZIP 274 declares these out of scope; ZIP 273's script layer must then not depend on them.
- Hülsing, Kudinov — https://eprint.iacr.org/2022/346 — the original SPHINCS+ proof had a flaw this paper repairs. Class: proof gaps in tweakable-hash arguments.
- Few-time signature reuse: FORS and WOTS security degrades with each signature beyond the planned budget. Bonsai plans for 2^21 (regular) and 2^28 (high-volume) signatures rather than SLH-DSA's 2^64, so anything that lets an attacker force or replay signing (host-driven signers, wallet restore, state rollback) is a path to forgery.

## Other context

- Press coverage (crypto.news, Unchained, 2026-12) describes Bonsai as a Valar Group / Zakura proposal with no security proof for its parameter set and no outside review; nothing technical beyond the ZIPs.
- Forum announcement — https://forum.zcashcommunity.com/t/preparing-zodl-for-nu8/60055 — public Testnet targeted for 2026-12-11, Mainnet "next week".

## Searches that found nothing

- Web: "Zcash NU8 Bonsai post-quantum transparent signature security audit review"; "Bonsai Valar Group Zcash SPHINCS signature ZIP 274 audit OR vulnerability OR review" — no audit reports, no CVEs.
- No `audits/` directory or audit report found in `bonsai`, `zcash_script`, `zakura`, `zakura-common`, `pq-fuzz`.
- CVE/NVD and RustSec were not searched separately from OSV. Past audits of the unchanged components (Orchard, Sapling, halo2, Zebra) were not collected; see `ecosystems/zcash/research.md` if it covers them.
