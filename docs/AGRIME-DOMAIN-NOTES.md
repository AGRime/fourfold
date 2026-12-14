# AGRime domain notes

This file is a domain overlay for audits whose `Ecosystem` is `agrime`. It is read by every agent through `docs/AUDIT-PROCESS.md`. It does **not** apply to `zcash`, `nu8`, or any other ecosystem.

## 中文速查

这份清单把 AGRime 常见的代码库分成五类：零知识电路/EVM 等价性、后量子签名与 ratchet、形式化一致性证明、跨链消息与合约、预言机与 L2。审计时先在这里找**属性模板**和**失败模式模板**，再按 fourfold 的正常流程去代码里验证。所有条目仍是 pattern level，不是具体文件行号。

## Scope of this overlay

- ZK circuits, proof systems, EVM bytecode ↔ circuit equivalence, gate/gas accounting
- Post-quantum signatures and key ratchets (forward secrecy, post-compromise security)
- Formal conformance proofs (Lean / extracted code / trusted base)
- Omnichain messaging and EVM contracts (ZetaChain-style)
- Oracle freshness and L2 / rollup state-transition determinism

Canonical property names: **soundness**, **completeness**, **equivalence**, **uniqueness**, **domain separation**, **forward secrecy**, **post-compromise security**, **replay resistance**, **authority binding**, **determinism**, **liveness**, **freshness**.

## Property catalogue: ready-to-use drafts

Use these as starting points for `/audit-init`. Keep the two-part shape: abstract invariant first, then an "including but not limited to" scope sentence.

### ZK circuit / EVM equivalence

- **Circuit soundness** — No witness for a false statement is accepted by the verifier; every accepted proof corresponds to a witness satisfying the intended relation. Scope: including but not limited to constraint generation, public-input binding, range checks, lookup arguments, permutation arguments, Fiat–Shamir transcript, and field/curve arithmetic.
- **Circuit completeness** — Every honest witness satisfying the intended relation produces a proof the verifier accepts. Scope: including but not limited to gate coverage, witness generation, table completeness, and boundary conditions.
- **Bytecode–circuit equivalence** — For every input accepted by the reference EVM bytecode, the circuit accepts exactly the same inputs and produces exactly the same public outputs, and rejects every input the bytecode rejects. Scope: including but not limited to opcode semantics, gas accounting, memory/stack layout, calldata decoding, revert handling, and exact gate-count assertions.
- **Measurement integrity** — Reported gas and AND-gate counts are deterministic functions of the program and match what the checker actually measured. Scope: including but not limited to counters, accumulation, serialization of results, and comparison logic in the equivalence checker.

### Post-quantum signatures and ratchets

- **Forward secrecy** — Compromise of current state does not let an adversary recover any past message key. Scope: including but not limited to ratchet-step ordering, key deletion, state更新, and derivation domain tags.
- **Post-compromise security** — After a compromise, honest ratchet progress restores fresh keys that the adversary cannot derive. Scope: including but not limited to DH/ratchet refresh, skipped-message caches, and rejection of stale keys.
- **Signature unforgeability with domain separation** — No adversary can produce a valid signature for one context by reusing a signature from another context. Scope: including but not limited to domain tags, public-key validation, message encoding, nonce generation, and signature canonicalization.

### Formal conformance

- **Theorem–implementation alignment** — The theorem statement formalizes exactly the guarantee the executable code claims to provide; no security-relevant behavior is assumed away by axioms, `sorry`, or unproved lemmas. Scope: including but not limited to the Lean model, extracted code, trusted-base list, and specification documents.
- **Trusted-base minimality** — Every axiom and every unproved assumption is enumerated and justified, and none of them implies the property being audited. Scope: including but not limited to imported theorems, `axiom` declarations, `opaque` definitions, and foreign-function boundaries.

### Omnichain messaging and contracts

- **Cross-chain message authenticity and replay resistance** — A message is accepted only if it was authorized by the claimed sender on the claimed chain, and no message can be applied twice or on a different chain. Scope: including but not limited to chain-id/domain binding, nonce tracking, signature verification, message hashing, and callback authorization.
- **Value conservation across chains** — No asset can be created, duplicated, or burned outside the intended mint/burn and lock/unlock paths when messages cross chains. Scope: including but not limited to escrow accounting, fee handling, revert/refund paths, and reorg/finality assumptions.

### Oracle and L2

- **Oracle freshness and authority** — Price or data is accepted only from an authorized signer set and within its declared staleness window. Scope: including but not limited to signer-set updates, timestamp checks, deviation thresholds, and fallback paths.
- **State-transition determinism** — Honest validators processing the same inputs in the same order reach identical state roots; no validator can force divergence through ordering, fee, or metadata choices. Scope: including but not limited to block/microblock ordering, timestamp sources, randomness, and validator-set changes.

## Failure-mode catalogue: pattern level

Use these to seed `failure-modes.md` and to critique an existing list.

### Circuits / equivalence

- Missing constraint on a witness bit, allowing non-unique witnesses
- Range bound off by one, or missing signed-overflow check
- Public input not bound to the intended instance, or bound in the wrong order
- Fiat–Shamir transcript absorbs fields in the wrong order or omits a domain tag
- Lookup table incomplete, or missing a boundary/permutation argument
- Non-canonical field or group encoding accepted where a unique encoding is required
- Missing subgroup-membership, cofactor, point-at-identity, or zero-scalar check
- EVM opcode implemented with wrong semantics on an edge case (revert, gas, memory expansion, calldata padding)
- Bytecode and circuit disagree on a branch that tests never exercise
- Gate/gas counter incremented in a path that is optimized away, or counted after the comparison

### Ratchets / PQ signatures

- Ratchet step skipped or applied out of order; stale key accepted
- Old key material not deleted, breaking forward secrecy
- Skipped-message cache unbounded or keyed without sender/chain context
- Signature accepted from another domain because the domain tag is missing or ambiguous
- Public key accepted without validation (identity, subgroup, length)
- Nonce reuse or insufficient entropy in signature generation
- Downgrade from PQ/hybrid mode to classical mode accepted silently

### Formal proofs

- `axiom` or `sorry` used for the very lemma that carries the security argument
- Theorem quantifies over a weaker model than the executable code
- Extracted code differs from the proven model in a security-relevant branch
- Trusted base omits a library, tactic, or foreign function that is relied on
- Specification drift: proof targets an old version of the protocol

### Cross-chain contracts

- Chain id / domain separator missing from the signed digest
- Nonce or message hash never marked consumed, enabling replay
- Message handler callable by an arbitrary caller instead of the verified bridge
- External call before state update, enabling reentrancy on the callback
- Revert/refund path leaves escrow inconsistent on one chain
- Fee or gas accounting depends on an untrusted caller-supplied value
- Reorg/finality assumption encoded as a magic constant with no check

### Oracle / L2

- Timestamp checked against the wrong clock, or staleness window applied to the wrong field
- Signer-set update accepted without the required threshold
- Deviation threshold bypassed by splitting updates
- State root computed from an ordering that differs between implementations
- Validator-set change applied at a different height in different components

## What agents should do with this file

1. `/audit-init`: when the chosen ecosystem is `agrime`, propose seed failure modes from the catalogues above, then ask the user to critique them. Do not copy a whole category as one item.
2. Enumerators: use the catalogues as recall prompts, not as answers. Every item still has to be grounded in the target's own specs and code, and must pass the scope and granularity checks in `docs/GRANULARITY-FLOORS.md`.
3. Auditors: when a property is one of the canonical names above, check the corresponding failure-mode pattern explicitly before concluding the item holds.
4. Validator: treat "equivalence asserted but not checked on an edge case" and "axiom/proof gap in the trusted base" as high-priority disproof attempts.
