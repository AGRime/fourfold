#!/usr/bin/env bash
#
# Everything needed to audit AGRime's active ZK / PQ / cross-chain work.
# Cloned into targets/agrime/. Safe to re-run; see scripts/ecosystem-lib.sh.
source "$(dirname "$0")/../../scripts/ecosystem-lib.sh"

# --- AGRime working copies ---
repo agrime-pq-ratchets        https://github.com/AGRime/pq-ratchets.git                    # PQ ratchets / equivalence work
repo agrime-verified-ethereum  https://github.com/AGRime/verified-ethereum.git              # formal conformance proofs
repo agrime-linera             https://github.com/AGRime/linera-protocol.git                # Linera protocol fork
repo agrime-zetachain          https://github.com/AGRime/zetachain.git                      # fork of zeta-chain/app-contracts
repo agrime-protocol-contracts https://github.com/AGRime/protocol-contracts.git             # fork of zeta-chain/protocol-contracts-evm
repo agrime-example-contracts  https://github.com/AGRime/example-contracts.git              # fork of zeta-chain/example-contracts
repo agrime-risc0              https://github.com/AGRime/risc0.git                          # RISC Zero zkVM fork
repo agrime-aleo               https://github.com/AGRime/awesome-aleo.git                   # Aleo/Leo context list
repo agrime-go-quai            https://github.com/AGRime/go-quai.git                        # Quai Network Go implementation
repo redstone-oracles          https://github.com/AGRime/redstone-oracles-monorepo.git      # oracle infrastructure

# --- Upstream references: read side by side with the forks ---
repo upstream-pq-ratchets        https://github.com/MuncleUscles/pq-ratchets.git
repo upstream-verified-ethereum  https://github.com/MuncleUscles/verified-ethereum.git
repo upstream-linera             https://github.com/linera-io/linera-protocol.git
repo upstream-app-contracts      https://github.com/zeta-chain/app-contracts.git
repo upstream-protocol-contracts https://github.com/zeta-chain/protocol-contracts-evm.git
repo upstream-risc0              https://github.com/risc0/risc0.git
repo upstream-go-quai            https://github.com/dominant-strategies/go-quai.git

# --- Specs and research are updated by /audit-ecosystem-update agrime ---
# doc evm-yellow-paper.pdf <url>            # uncomment when an audit needs it
# doc pq-signature-draft.txt <url>          # uncomment when an audit needs it

finish
