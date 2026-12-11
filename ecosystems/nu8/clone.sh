#!/usr/bin/env bash
#
# Everything needed to audit the Zcash NU8 network upgrade, cloned into
# targets/nu8/. Safe to re-run: existing repos are fetched and fast-forwarded.
# See scripts/ecosystem-lib.sh and ECOSYSTEM.md.
#
# NU8 (ZIP 280) = ZIP 219, 233, 248, 273, 274, 1018, 2002 at consensus, plus
# ZIP 316 updates and ZIP 333 for wallets. Where a repo's NU8 work is not yet
# merged, the open PR's head branch gets its own directory, named <repo>-pr<N>
# or <repo>-nu8, next to the default branch.
source "$(dirname "$0")/../../scripts/ecosystem-lib.sh"

RAW=https://raw.githubusercontent.com

# --- Specifications: ZIPs ---
repo zips                      https://github.com/zcash/zips.git                               # ZIPs 219/233/248/273/274/280/316/333/1018/2002 in zips/, protocol spec in protocol/ (main)

# Open spec PRs that change NU8 ZIPs: the PR head's copy of each changed file.
doc  zip-0219.pr1553-nu8-fixes.md     $RAW/zcash/zips/nu8-fixes/zips/zip-0219.md               # zips#1553 "NU8 fixes"
doc  zip-0233.pr1553-nu8-fixes.md     $RAW/zcash/zips/nu8-fixes/zips/zip-0233.md               # zips#1553
doc  zip-0248.pr1553-nu8-fixes.rst    $RAW/zcash/zips/nu8-fixes/zips/zip-0248.rst              # zips#1553 (largest change: +179 lines)
doc  zip-0273.pr1553-nu8-fixes.md     $RAW/zcash/zips/nu8-fixes/zips/zip-0273.md               # zips#1553
doc  zip-0280.pr1553-nu8-fixes.md     $RAW/zcash/zips/nu8-fixes/zips/zip-0280.md               # zips#1553
doc  zip-0333.pr1553-nu8-fixes.md     $RAW/zcash/zips/nu8-fixes/zips/zip-0333.md               # zips#1553
doc  zip-1018.pr1553-nu8-fixes.md     $RAW/zcash/zips/nu8-fixes/zips/zip-1018.md               # zips#1553
doc  zip-2002.pr1553-nu8-fixes.rst    $RAW/zcash/zips/nu8-fixes/zips/zip-2002.rst              # zips#1553
doc  zip-0274.pr1537-review-fixes.md  $RAW/zcash/zips/zip-274-review-1533/zips/zip-0274.md      # zips#1537: ZIP 274 after the #1533 review
doc  zip-0273.pr1537-review-fixes.md  $RAW/zcash/zips/zip-274-review-1533/zips/zip-0273.md      # zips#1537
doc  zip-0316.pr1522-reencode-prefix.rst  $RAW/zcash/zips/zip-0316-reencode-prefix/zips/zip-0316.rst       # zips#1522: Revision 2 UA re-encoding
doc  zip-0316.pr1550-bech32m-padding.rst  $RAW/zcash/zips/zip-316-bech32m-padding-case/zips/zip-0316.rst   # zips#1550
doc  zip-0316.pr1541-tu-transparent.rst   $RAW/p0mvn/zips/roman/mac/claude/zip316-tu-requires-transparent/zips/zip-0316.rst  # zips#1541 (draft): `tu` addresses need a transparent item
doc  zip-0374.pr1549-pczt-v3.md       $RAW/zcash/zips/zip-374-pczt-v3/zips/zip-0374.md         # zips#1549: PCZT v3 for v7 transactions

# Draft ZIPs not in zcash/zips main.
doc  draft-ford-lightwallet-pq-transparent.pr1530.md   $RAW/zcashlabs/zips/draft-ford-lightwallet-pq-transparent/zips/draft-ford-lightwallet-pq-transparent.md   # zips#1530: light client protocol extensions for PQ outputs
doc  draft-valargroup-post-quantum-transparent-wallet.md     $RAW/valargroup/zips/evan/pq-wallet-zip/zips/draft-valargroup-post-quantum-transparent-wallet.md     # valargroup/zips#45: PQ wallet rules and conformance properties (cited by ZIP 333; pq-fuzz's property IDs)
doc  draft-valargroup-post-quantum-transparent-signature.md  $RAW/valargroup/zips/evan/pq-wallet-zip/zips/draft-valargroup-post-quantum-transparent-signature.md  # valargroup/zips#45: earlier signature draft, predecessor of ZIP 274
doc  draft-valargroup-post-quantum-transparent-signature.pr35-release-rule.md  $RAW/valargroup/zips/2cc124b1156604d9567ca284a006f010f00a39bd/zips/draft-valargroup-post-quantum-transparent-signature.md  # valargroup/zips#35 (closed, not merged): signer release rule the Valar wallet draft restates; pinned to the PR head
doc  draft-marek-compact-block-relay.pr1429.md   $RAW/upbqdn/zips/compact-block-relay/zips/draft-marek-compact-block-relay.md   # zips#1429: draft Compact Block Relay ZIP; Zebra follows its relay checks and peer-misbehaviour rules

# --- Specifications: Bonsai and supporting material ---
repo bonsai                    https://github.com/valargroup/bonsai.git                        # Bonsai (ZIP 274) reference implementation `zpq-blake2-160`; docs/spec.md, docs/security.md, vectors/
repo sphincs-evidence          https://github.com/valargroup/sphincs-evidence.git              # measurements and models behind Bonsai's parameters (cited by ZIP 274)
repo pqzcash                   https://github.com/zcash/pqzcash.git                            # Post-Quantum Zcash book; ragu-pcs/auth-bonsai.md (cited by ZIP 274)
repo zcash-test-vectors        https://github.com/zcash/zcash-test-vectors.git                 # test vector generators, including v7/ZIP 248
repo lightwallet-protocol      https://github.com/zcash/lightwallet-protocol.git               # light client gRPC protobufs (main)
repo lightwallet-protocol-pr39 https://github.com/zcashlabs/lightwallet-protocol.git feat/pq-transparent   # lightwallet-protocol#39 (draft): PQ compact fields and addresses

repo bonsai-lean-pr7            https://github.com/valargroup/bonsai.git roman/mac/codex/lean-current-profile   # bonsai#7 (supersedes #5): Lean model in formal/ bounding FORS coverage; models the earlier 7,860-byte construction
doc  bonsai-site-overview.html             https://bonsai.zakura.com/                                      # Bonsai project site
doc  bonsai-site-integration.html          https://bonsai.zakura.com/integration                           # integration guide and verification benchmark (cited by ZIP 273)
doc  bonsai-verification-55798eb.csv       https://bonsai.zakura.com/verification-55798eb.csv              # raw samples behind the integration page's verification benchmark
doc  bonsai-verification-55798eb.zip       https://bonsai.zakura.com/verification-55798eb.zip              # its reproduction kit (README, Cargo project, samples); unpacked by hand beside it
doc  bonsai-parameter-study.html           https://bonsai.valargroup.dev/                                  # parameter study on design tradeoffs
doc  zakura-bonsai-testnet.html            https://zakura.com/bonsai-testnet/                              # NU8 testnet fork instructions and the "generation 3" pins wallets build against

# --- Specifications: papers and standards the NU8 ZIPs build on ---
doc  fips-205-slh-dsa.pdf                  https://nvlpubs.nist.gov/nistpubs/FIPS/NIST.FIPS.205.pdf        # SLH-DSA; Bonsai keeps its structure and addressing
doc  sphincsplus-r3.1-specification.pdf    https://sphincs.org/data/sphincs+-r3.1-specification.pdf        # SPHINCS+ v3.1 submission; bit-security method
doc  eprint-2019-1086-sphincsplus-framework.pdf   https://eprint.iacr.org/2019/1086.pdf                    # The SPHINCS+ Signature Framework
doc  eprint-2022-346-sphincsplus-tight-proof.pdf  https://eprint.iacr.org/2022/346.pdf                     # Hülsing, Kudinov: tight security proof Bonsai's argument follows
doc  eprint-2022-778-sphincsplus-c.pdf     https://eprint.iacr.org/2022/778.pdf                            # SPHINCS+C: WOTS+C fixed digit sum (Bonsai deviates in two ways)
doc  eprint-2015-1256-multi-target.pdf     https://web.archive.org/web/2023id_/https://eprint.iacr.org/2015/1256.pdf   # multi-target attacks in hash-based signatures (eprint refuses scripts; dated Archive copy)
doc  eprint-2022-1061-sphincs-sha256-cat5.pdf     https://eprint.iacr.org/2022/1061.pdf                    # Perlner, Kelsey, Cooper: internal-state collisions
doc  eprint-2020-1525-buff.pdf             https://eprint.iacr.org/2020/1525.pdf                           # BUFF: properties beyond unforgeability (out of scope per ZIP 274)
doc  eprint-2018-102-grafting-trees.pdf    https://tprest.github.io/pdf/pub/grafting-trees.pdf             # Grafting Trees (eprint 2018/102): fault attack on the SPHINCS framework; author's copy
doc  eprint-2023-042-sphincs-faults.pdf    https://eprint.iacr.org/2023/042.pdf                            # Genêt: protecting SPHINCS+ against faults
doc  eprint-2016-827-blake2-modes.pdf      https://eprint.iacr.org/2016/827.pdf                            # security of BLAKE2's modes (keyed mode, personalization)
doc  eprint-2013-467-analysis-of-blake2.pdf       https://eprint.iacr.org/2013/467.pdf                     # Analysis of BLAKE2
doc  rfc7693-blake2.txt                    https://www.rfc-editor.org/rfc/rfc7693.txt                      # BLAKE2
doc  blake2-paper.pdf                      https://www.blake2.net/blake2.pdf                               # BLAKE2 specification paper: parameter block, salt and personalization (RFC 7693 leaves these out)
doc  nist-pqc-cfp-2016.pdf                 https://csrc.nist.gov/CSRC/media/Projects/Post-Quantum-Cryptography/documents/call-for-proposals-final-dec-2016.pdf   # NIST PQC call for proposals; security categories and MAXDEPTH (4.A.5)
doc  arxiv-quant-ph-9705002-bht-collisions.pdf  https://arxiv.org/pdf/quant-ph/9705002                     # Brassard, Høyer, Tapp: quantum collision search (the figure bonsai/docs/security.md quotes)
doc  bernstein-2009-collision-cost.pdf     https://cr.yp.to/hash/collisioncost-20090823.pdf                # Bernstein: cost analysis of hash collisions, quantum vs classical
doc  eprint-2017-847-quantum-collisions.pdf     https://eprint.iacr.org/2017/847.pdf                       # Chailloux, Naya-Plasencia, Schrottenloher: quantum collision search with small quantum memory
doc  nist-sp-800-230-ipd.pdf               https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-230.ipd.pdf   # SLH-DSA limited-signature parameter sets
doc  eprint-2015-515-blake-preimage.pdf    https://web.archive.org/web/2023id_/https://eprint.iacr.org/2015/515.pdf    # Espitau, Fouque, Karpman: preimage attacks on reduced BLAKE
doc  eprint-2006-043-hmac-proof.pdf        https://web.archive.org/web/2023id_/https://eprint.iacr.org/2006/043.pdf    # Bellare: HMAC without collision resistance (bonsai/docs/security.md, keyed BLAKE2 vs HMAC)
doc  fips-180-4-sha.pdf                    https://nvlpubs.nist.gov/nistpubs/FIPS/NIST.FIPS.180-4.pdf      # SHA-2 (OP_SHA256/OP_HASH256 in PQ bodies)
doc  bip-0016.mediawiki                    $RAW/bitcoin/bips/master/bip-0016.mediawiki                     # P2SH; ZIP 273 PQ outputs deviate from it
doc  bip-0065.mediawiki                    $RAW/bitcoin/bips/master/bip-0065.mediawiki                     # OP_CHECKLOCKTIMEVERIFY
doc  bip-0342.mediawiki                    $RAW/bitcoin/bips/master/bip-0342.mediawiki                     # Tapscript; model for OP_CHECKPQSIGADD
doc  bip-0044.mediawiki                    $RAW/bitcoin/bips/master/bip-0044.mediawiki                     # account hierarchy (ZIP 333)
doc  bip-0032.mediawiki                    $RAW/bitcoin/bips/master/bip-0032.mediawiki                     # HD derivation (legacy transparent keys beside ZIP 333)
doc  bip-0039.mediawiki                    $RAW/bitcoin/bips/master/bip-0039.mediawiki                     # mnemonic seeds (wallet seed audits)
doc  slip-0044.md                          $RAW/satoshilabs/slips/master/slip-0044.md                      # coin types (ZIP 333)
doc  bip-0030.mediawiki                    $RAW/bitcoin/bips/master/bip-0030.mediawiki                     # duplicate txids; protocol.tex applies it from genesis
doc  bip-0034.mediawiki                    $RAW/bitcoin/bips/master/bip-0034.mediawiki                     # coinbase height; applied from genesis
doc  bip-0066.mediawiki                    $RAW/bitcoin/bips/master/bip-0066.mediawiki                     # strict DER; ZIP 248 cites it for legacy signatures in v7
doc  cargo-specifying-dependencies.html    https://doc.rust-lang.org/cargo/reference/specifying-dependencies.html   # Cargo version requirements and pre-releases (which Bonsai releases a caret requirement admits)

# --- Full nodes (consensus) ---
repo zebra                     https://github.com/ZcashFoundation/zebra.git                    # Zebra; NU8 merged on main (v7 txs, PQ spends, ZIP 219/233/1018)
repo zakura                    https://github.com/zakura-core/zakura.git                       # Zakura, a second full node (Zebra fork); NU8 on main
repo zcashd-compat             https://github.com/valargroup/zcashd.git                        # zcashd wallet shim that re-checks blocks beside a Zakura node (default branch zcashd-compat, pre-NU8)
repo zcashd-compat-nu8         https://github.com/valargroup/zcashd.git nu8/release-2          # valargroup/zcashd#76 (draft): widest tip of the nu8/* PR stack (#53-#77)

# --- Consensus and wallet libraries ---
repo librustzcash              https://github.com/zcash/librustzcash.git                       # zcash_primitives, zcash_transparent, zcash_address, zcash_keys, pczt, ...; most NU8 work merged on main
repo librustzcash-pr3563       https://github.com/zcash/librustzcash.git feature/pq3530-builder-on-3558-20261210   # librustzcash#3563: build and sign V7 PQ transparent transactions
repo librustzcash-pr3567       https://github.com/zcash/librustzcash.git zip333-keys           # librustzcash#3567 (draft): ZIP 333 PQ key derivation
repo librustzcash-pr3571       https://github.com/zcash/librustzcash.git bonsai-single-key-body   # librustzcash#3571: recognize single-key bodies
repo librustzcash-pr3462       https://github.com/zcash/librustzcash.git zip248-pczt           # librustzcash#3572 (draft, PCZT v3) <- #3462: ZIP 248 V7 PCZT workflows
repo librustzcash-pr3463       https://github.com/zcash/librustzcash.git zip248-consumers      # librustzcash#3463: ZIP 248 wallet-parsing tests; branch is stale (2026-12-07) and not rebased on #3462
repo zcash_script              https://github.com/ZcashFoundation/zcash_script.git             # script interpreter; PQ script evaluation (ZIP 273) merged in 0.7.0-pre.0
repo orchard                   https://github.com/zcash/orchard.git                            # Orchard/Ironwood; ZIP 248 per-action sighashes (0.17.0-pre.0). No circuit change in NU8.
repo sapling-crypto            https://github.com/zcash/sapling-crypto.git                     # Sapling; ZIP 248 per-spend sighashes (0.10.0-pre.0)
repo zakura-common             https://github.com/zakura-core/common.git                       # Zakura's fork of the whole crypto stack (primitives, transparent, script, orchard, halo2, ...)
repo zakura-wallet-libs        https://github.com/zakura-core/wallet-libraries.git             # Zakura's wallet-layer librustzcash fork; PQ keys, signing budget, settlement
repo zodl-wallet-libs          https://github.com/zodl-inc/zakura-wallet-libraries.git feature/librustzcash-nu8-pre   # Zodl's fork of the above; zakura-wallet-libraries#7 (base zodl/v0.1.0-rc9.6-nu8)

# --- Indexers and light-client servers ---
repo zallet                    https://github.com/zcash/zallet.git                             # Zallet RPC wallet (main, pre-NU8); formerly zcash/wallet
repo zallet-nu8                https://github.com/zcash/zallet.git nu8                         # zallet#1007: build against the NU8 pre-releases
repo zinder                    https://github.com/ZcashFoundation/zinder.git                   # Zinder indexer (main)
repo zinder-nu8                https://github.com/ZcashFoundation/zinder.git nu8               # zinder#1060: decode v7 transactions
repo zingod                    https://github.com/zingolabs/zingod.git                         # Zingod indexer (main, pre-NU8)
repo zingod-nu8                https://github.com/zingolabs/zingod.git feat/nu8-stack          # zingod#27: v7 decoding, PQ coins indexed (patches to personal zebra/librustzcash forks)
repo lightwalletd              https://github.com/zcash/lightwalletd.git                       # lightwalletd (master, pre-NU8)
repo lightwalletd-pr649        https://github.com/zcashlabs/lightwalletd.git feat/pq-transparent-serving   # lightwalletd#647 <- #648 <- #649: v7 parser, PQ lists, PQ serving

# --- Wallets ---
repo zingolib                  https://github.com/zingolabs/zingolib.git                       # Zingo wallet library (dev)
repo zingolib-pr3330           https://github.com/zingolabs/zingolib.git refactor/address-hierarchy   # zingolib#3330 (draft): addresses on the librustzcash hierarchy (NU8)
repo zingolib-pr3322           https://github.com/distractedm1nd/zingolib.git feat/nu8-emergency-branch-id   # zingolib#3322 (draft): NU8 branch id, testnet height, ZIP 219 wallet rule
repo zodl-android              https://github.com/zodl-inc/zodl-android.git                    # Zodl Android; no NU8 code public yet (see ECOSYSTEM.md)
repo zodl-ios                  https://github.com/zodl-inc/zodl-ios.git                        # Zodl iOS; no NU8 code public yet
repo zodl-android-wallet-sdk   https://github.com/zodl-inc/zodl-android-wallet-sdk.git         # Android SDK the Zodl app builds on; no NU8 code public yet
repo zodl-swift-wallet-sdk     https://github.com/zodl-inc/zodl-swift-wallet-sdk.git           # iOS SDK (includes the Rust FFI); no NU8 code public yet

repo nozy-wallet               https://github.com/LEONINE-DAO/Nozy-wallet.git                  # Nozy wallet (third party); nozy-bonsai crate and NU8 testnet flows on the default branch
repo cake-zkool2               https://github.com/cake-tech/zkool2.git 69a83bb52637f6032739d7b55cdb53223cc66351   # Cake Wallet's fork of the zkool Rust wallet engine, at the commit cw_zcash/pubspec.yaml pins
repo cake_wallet               https://github.com/cake-tech/cake_wallet.git cyjan-NU8-zcash-p2   # Cake Wallet (third party, multi-coin); NU8 Zcash work on branches cyjan-NU8-zcash-p1/p2
repo vizor-wallet              https://github.com/valargroup/vizor-wallet.git adam/bonsai-common-main-repin   # Vizor wallet (Valar fork); Bonsai work on this branch

# --- Hardware wallet signers ---
repo pczt-ledger               https://github.com/zodl-inc/pczt-ledger.git feature/nu8         # pczt-ledger#31: PCZT signing engine for Ledger on the NU8 librustzcash
repo app-zcash                 https://github.com/valargroup/app-zcash.git adam/bonsai-mainnet # Ledger app; app-zcash#14-#19 (drafts): NU8 branch id, v7 parsing, Bonsai keys and signing (stack tip)
repo keystone3-firmware        https://github.com/valargroup/keystone3-firmware.git adam/bonsai-any-network   # Keystone firmware; #41-#51 (drafts): Bonsai signer over the QR flow (stack tip)

# --- Fuzzing and differential testing ---
repo pq-fuzz                   https://github.com/valargroup/pq-fuzz.git                       # 40-target fuzz campaign over Bonsai, v7, PQ script, wallets, firmware; findings in docs/findings/

# --- Forks that NU8 branches pin by git revision (not otherwise fetched) ---
repo keystone-librustzcash     https://github.com/valargroup/librustzcash.git 22b1d44857e3f5a2e809ef9409bc5580c4f69071   # every zcash_* crate in keystone3-firmware/rust/Cargo.toml is patched to this
repo keystone-zakura-common    https://github.com/zakura-core/common.git 76ad233f117a9783b33b076c24f20e13f5860917        # zakura-* crates in keystone3-firmware/bonsai-regtest-signer
repo keystone-wallet-libs      https://github.com/zakura-core/wallet-libraries.git 129463f6b60d7f801678001d58dd984729ab95f7   # zakura-pczt in keystone3-firmware/bonsai-regtest-signer
repo zingod-librustzcash       https://github.com/elicbarbieri/librustzcash.git 6a01b6c5a8a9c63562ad4a498a44bca385ff5761  # zcash_* crates patched in zingod-nu8
repo zingod-zebra              https://github.com/elicbarbieri/zebra.git 5c51e8331880ef1c5ac3e6c7545a350cd8c69a59         # zebra-chain / zebra-network pinned by zingod-nu8

# --- Security-critical dependencies, at the versions each lockfile pins ---
# Each list is the full transitive closure (normal dependencies only, down to leaf
# crates) of the workspace's consensus, key-handling and cryptography crates, filtered
# to crates on a cryptographic, arithmetic, encoding or parsing path. A name that stops
# being a dependency fails loudly; regenerate the list from cargo metadata then.
# Crates from a git source land in deps/ only if no crate of the same name and version
# is already there, so git-patched stacks are also cloned as repos above.
# Zebra (crates.io pre-releases of the NU8 stack).
rust_deps zebra \
    addchain aead aes arrayref arrayvec base64ct bech32 bellman bip32 bitvec blake2 blake2b_simd \
    blake2s_simd block-buffer bls12_381 bounded-vec bs58 byteorder cbc chacha20 chacha20poly1305 cipher \
    cmov constant_time_eq corez cpubits cpufeatures crypto-common ctutils curve25519-dalek der digest \
    ed25519-zebra equihash f4jumble ff ff_derive fixed-hash fpe generic-array getrandom groth16 group \
    halo2_gadgets halo2_legacy_pdqsort halo2_poseidon halo2_proofs hex hmac hybrid-array \
    incrementalmerkletree inout jubjub maybe-rayon memuse nonempty num-bigint num-integer num-traits \
    orchard pairing pasta_curves poly1305 ppv-lite86 primitive-types rand rand_chacha rand_core \
    rand_xorshift reddsa redjubjub ripemd sapling-crypto secp256k1 secp256k1-sys secrecy sha1 sha2 \
    sinsemilla subtle typenum uint universal-hash zcash_address zcash_encoding zcash_history zcash_keys \
    zcash_note_encryption zcash_primitives zcash_proofs zcash_protocol zcash_script zcash_spec \
    zcash_transparent zerocopy zeroize zip32 zpq-blake2-160

# Zakura (published zakura-* forks of the same stack).
rust_deps zakura \
    aead arrayref arrayvec base64ct bech32 bip32 blake2 blake2b_simd blake2s_simd block-buffer \
    bounded-vec bs58 chacha20 chacha20poly1305 cipher cmov constant_time_eq corez cpufeatures \
    crypto-common ctutils curve25519-dalek der digest ed25519-zebra ff generic-array getrandom group hex \
    hmac hybrid-array incrementalmerkletree inout maybe-rayon memuse nonempty num-traits poly1305 \
    ppv-lite86 rand rand_chacha rand_core rand_xorshift ripemd secp256k1 secp256k1-sys sha1 sha2 subtle \
    typenum universal-hash zakura-address zakura-bellman zakura-bls12-381 zakura-equihash \
    zakura-halo2-gadgets zakura-halo2-poseidon zakura-halo2-proofs zakura-jubjub zakura-note-encryption \
    zakura-orchard zakura-orchard-legacy zakura-pairing zakura-pasta-curves zakura-primitives \
    zakura-protocol zakura-reddsa zakura-redjubjub zakura-sapling-crypto zakura-sinsemilla \
    zakura-transparent zakura-zcash-script zcash_spec zerocopy zeroize zip32 zpq-blake2-160

# librustzcash (workspace crates are path dependencies; this is what they pull from outside).
rust_deps librustzcash \
    addchain aead aes arrayref arrayvec bech32 bellman bip32 bitvec blake2 blake2b_simd blake2s_simd \
    block-buffer bls12_381 bounded-vec bs58 byteorder cbc chacha20 chacha20poly1305 cipher cmov \
    constant_time_eq corez cpubits cpufeatures crypto-common ctutils digest ff ff_derive fixed-hash fpe \
    generic-array getrandom groth16 group halo2_gadgets halo2_legacy_pdqsort halo2_poseidon halo2_proofs \
    hex hmac hybrid-array incrementalmerkletree inout jubjub maybe-rayon memuse nonempty num-bigint \
    num-integer num-traits orchard pairing pasta_curves poly1305 postcard ppv-lite86 primitive-types \
    rand rand_chacha rand_core rand_xorshift reddsa redjubjub ripemd sapling-crypto secp256k1 \
    secp256k1-sys secrecy serde_with sha1 sha2 shardtree sinsemilla subtle typenum uint universal-hash \
    zcash_note_encryption zcash_script zcash_spec zeroize zip32 zpq-blake2-160

# zcash_script (Bonsai verification is supplied by the caller, so zpq-blake2-160 is not a dependency here).
rust_deps zcash_script \
    arrayvec blake2b_simd block-buffer bounded-vec constant_time_eq cpufeatures crypto-common digest \
    generic-array hex ripemd secp256k1 secp256k1-sys sha1 sha2 typenum

# Bonsai.
rust_deps bonsai \
    blake2 block-buffer cpufeatures crypto-common digest generic-array sha2 subtle typenum zeroize

# Zakura wallet libraries.
rust_deps zakura-wallet-libs \
    aead aes arrayvec bech32 bip32 blake2 blake2b_simd blake2s_simd block-buffer bounded-vec bs58 \
    byteorder cbc chacha20 chacha20poly1305 cipher cmov constant_time_eq corez cpubits cpufeatures \
    crypto-common ctutils digest ff fpe generic-array getrandom group hex hmac hybrid-array \
    incrementalmerkletree inout maybe-rayon memuse nonempty num-bigint num-integer num-traits poly1305 \
    postcard ppv-lite86 rand rand_chacha rand_core rand_xorshift ripemd secp256k1 secp256k1-sys secrecy \
    sha1 sha2 subtle typenum universal-hash zakura-address zakura-bellman zakura-bls12-381 \
    zakura-equihash zakura-halo2-gadgets zakura-halo2-poseidon zakura-halo2-proofs zakura-jubjub \
    zakura-keys zakura-note-encryption zakura-orchard zakura-orchard-legacy zakura-pairing \
    zakura-pasta-curves zakura-primitives zakura-proofs zakura-protocol zakura-reddsa zakura-redjubjub \
    zakura-sapling-crypto zakura-sinsemilla zakura-transparent zakura-zcash-script zakura-zip321 \
    zcash_encoding zcash_spec zerocopy zeroize zip32 zpq-blake2-160

# Zodl's wallet libraries fork.
rust_deps zodl-wallet-libs \
    addchain aead aes arrayvec bech32 bip32 bitvec blake2b_simd blake2s_simd block-buffer bounded-vec \
    bs58 byteorder cbc chacha20 chacha20poly1305 cipher cmov constant_time_eq corez cpubits cpufeatures \
    crypto-common ctutils digest ff ff_derive fpe generic-array getrandom group hex hmac hybrid-array \
    incrementalmerkletree inout maybe-rayon memuse nonempty num-bigint num-integer num-traits poly1305 \
    postcard ppv-lite86 rand rand_chacha rand_core rand_xorshift ripemd secp256k1 secp256k1-sys secrecy \
    serde_with sha1 sha2 shardtree subtle typenum universal-hash zakura-address zakura-bellman \
    zakura-bls12-381 zakura-equihash zakura-halo2-gadgets zakura-halo2-poseidon zakura-halo2-proofs \
    zakura-jubjub zakura-keys zakura-note-encryption zakura-orchard zakura-orchard-legacy zakura-pairing \
    zakura-pasta-curves zakura-primitives zakura-proofs zakura-protocol zakura-reddsa zakura-redjubjub \
    zakura-sapling-crypto zakura-sinsemilla zakura-transparent zakura-zip321 zcash_encoding zcash_script \
    zcash_spec zerocopy zeroize zip32

# zcashd-compat's Rust side (src/rust).
rust_deps zcashd-compat-nu8 \
    aead aes arrayref arrayvec base64ct bech32 bip0039 bip32 blake2 blake2b_simd blake2s_simd \
    block-buffer bounded-vec bs58 byteorder cbc chacha20 chacha20poly1305 cipher cmov constant_time_eq \
    corez cpubits cpufeatures crypto-common ctutils curve25519-dalek der digest ed25519-zebra ff \
    fixed-hash fpe generic-array getrandom group hex hmac hybrid-array incrementalmerkletree inout \
    maybe-rayon memuse nonempty num-bigint num-integer num-traits pbkdf2 poly1305 ppv-lite86 \
    primitive-types rand rand_chacha rand_core rand_xorshift ripemd secp256k1 secp256k1-sys sha1 sha2 \
    subtle typenum uint unicode-normalization universal-hash zakura-address zakura-bellman \
    zakura-bls12-381 zakura-equihash zakura-halo2-gadgets zakura-halo2-poseidon zakura-halo2-proofs \
    zakura-jubjub zakura-note-encryption zakura-orchard zakura-orchard-legacy zakura-pairing \
    zakura-pasta-curves zakura-primitives zakura-proofs zakura-protocol zakura-reddsa zakura-redjubjub \
    zakura-sapling-crypto zakura-sinsemilla zakura-transparent zakura-zcash-script zcash_encoding \
    zcash_history zcash_spec zerocopy zeroize zip32 zpq-blake2-160

# Zallet on its nu8 branch.
rust_deps zallet-nu8 \
    addchain aead aes arrayref arrayvec bech32 bellman bip0039 bip32 bitvec blake2b_simd blake2s_simd \
    block-buffer bls12_381 bounded-vec bs58 byteorder cbc chacha20 chacha20poly1305 cipher cmov \
    constant_time_eq corez cpubits cpufeatures crypto-common ctutils digest equihash f4jumble ff \
    ff_derive fpe generic-array getrandom groth16 group halo2_gadgets halo2_legacy_pdqsort \
    halo2_poseidon halo2_proofs hex hmac hybrid-array incrementalmerkletree inout jubjub maybe-rayon \
    memuse nonempty num-bigint num-integer num-traits orchard pairing pasta_curves pbkdf2 pczt poly1305 \
    postcard ppv-lite86 rand rand_chacha rand_core reddsa redjubjub ripemd sapling-crypto secp256k1 \
    secp256k1-sys secrecy serde_with sha1 sha2 shardtree sinsemilla subtle typenum uint \
    unicode-normalization universal-hash zcash_address zcash_client_backend zcash_client_sqlite \
    zcash_encoding zcash_keys zcash_note_encryption zcash_primitives zcash_proofs zcash_protocol \
    zcash_script zcash_spec zcash_transparent zerocopy zeroize zip32 zip321

# Zinder on its nu8 branch.
rust_deps zinder-nu8 \
    addchain aead aes arrayvec base64ct bech32 bellman bip32 bitvec blake2b_simd blake2s_simd \
    block-buffer bls12_381 bounded-vec bs58 byteorder cbc chacha20 chacha20poly1305 cipher cmov \
    constant_time_eq corez cpubits cpufeatures crypto-common ctutils curve25519-dalek der digest \
    ed25519-zebra equihash f4jumble ff ff_derive fixed-hash fpe generic-array getrandom groth16 group \
    halo2_gadgets halo2_legacy_pdqsort halo2_poseidon halo2_proofs hex hmac hybrid-array \
    incrementalmerkletree inout jubjub maybe-rayon memuse nonempty num-bigint num-integer num-traits \
    orchard pairing pasta_curves poly1305 ppv-lite86 primitive-types rand rand_chacha rand_core \
    rand_xorshift reddsa redjubjub ripemd sapling-crypto secp256k1 secp256k1-sys sha1 sha2 sinsemilla \
    subtle typenum uint universal-hash zcash_address zcash_encoding zcash_history zcash_note_encryption \
    zcash_primitives zcash_protocol zcash_script zcash_spec zcash_transparent zerocopy zeroize zip32

# Zingod on its NU8 branch.
rust_deps zingod-nu8 \
    addchain aead aes arrayref arrayvec base64ct bech32 bellman bip32 bitvec blake2 blake2b_simd \
    blake2s_simd block-buffer bls12_381 bounded-vec bs58 byteorder cbc chacha20 chacha20poly1305 cipher \
    cmov constant_time_eq corez cpubits cpufeatures crypto-common ctutils curve25519-dalek der digest \
    ed25519-zebra equihash f4jumble ff ff_derive fixed-hash fpe generic-array getrandom groth16 group \
    halo2_gadgets halo2_legacy_pdqsort halo2_poseidon halo2_proofs hex hmac hybrid-array \
    incrementalmerkletree inout jubjub maybe-rayon memuse nonempty num-bigint num-integer num-traits \
    orchard pairing pasta_curves poly1305 ppv-lite86 primitive-types rand rand_chacha rand_core \
    rand_xorshift reddsa redjubjub ripemd sapling-crypto secp256k1 secp256k1-sys sha1 sha2 sinsemilla \
    subtle typenum uint universal-hash zcash_address zcash_encoding zcash_history zcash_note_encryption \
    zcash_primitives zcash_protocol zcash_script zcash_spec zcash_transparent zerocopy zeroize zip32 \
    zpq-blake2-160

# pczt-ledger (host-side Ledger signing engine).
rust_deps pczt-ledger \
    addchain aead aes arrayvec bech32 bellman bip32 bitvec blake2b_simd blake2s_simd block-buffer \
    bls12_381 bounded-vec bs58 byteorder cbc chacha20 chacha20poly1305 cipher cmov constant_time_eq \
    corez cpubits cpufeatures crypto-common ctutils digest equihash f4jumble ff ff_derive fpe \
    generic-array getrandom groth16 group halo2_gadgets halo2_legacy_pdqsort halo2_poseidon halo2_proofs \
    hex hmac hybrid-array incrementalmerkletree inout jubjub maybe-rayon memuse nonempty num-bigint \
    num-integer num-traits orchard pairing pasta_curves pczt poly1305 postcard ppv-lite86 rand \
    rand_chacha rand_core reddsa redjubjub ripemd sapling-crypto secp256k1 secp256k1-sys secrecy \
    serde_with sha1 sha2 sinsemilla subtle typenum uint universal-hash zcash_address zcash_encoding \
    zcash_keys zcash_note_encryption zcash_primitives zcash_protocol zcash_script zcash_spec \
    zcash_transparent zerocopy zeroize zip32

# Ledger app, including the Ledger device SDK it reads the seed through.
rust_deps app-zcash \
    addchain aead aes arrayref arrayvec bech32 bip32 bitvec blake2b_simd blake2s_simd block-buffer \
    bls12_381 bounded-vec bs58 byteorder cbc chacha20 chacha20poly1305 cipher cmov constant_time_eq \
    corez cpubits cpufeatures crypto-common ctutils digest equihash ff ff_derive fpe generic-array \
    getrandom group halo2_gadgets halo2_legacy_pdqsort halo2_poseidon halo2_proofs hex hmac hybrid-array \
    incrementalmerkletree inout jubjub ledger_device_sdk ledger_secure_sdk_sys maybe-rayon memuse \
    nonempty num-bigint num-integer num-traits pasta_curves poly1305 ppv-lite86 rand rand_chacha \
    rand_core rand_xorshift redjubjub ripemd sha1 sha2 sinsemilla subtle typenum uint universal-hash \
    zcash_address zcash_encoding zcash_note_encryption zcash_primitives zcash_protocol zcash_script \
    zcash_spec zcash_transparent zerocopy zeroize zip32

# Keystone's Bonsai signer crate. (keystone3-firmware/rust itself is not resolved here: cargo metadata there needs a very large unrelated git dependency.)
rust_deps keystone3-firmware/bonsai-regtest-signer \
    aead arrayvec bech32 bip32 blake2 blake2b_simd blake2s_simd block-buffer bounded-vec bs58 chacha20 \
    chacha20poly1305 cipher cmov constant_time_eq corez cpufeatures crypto-common ctutils digest ff \
    generic-array getrandom group hex hmac hybrid-array incrementalmerkletree inout memuse nonempty \
    num-traits poly1305 postcard rand rand_core rand_xorshift ripemd secp256k1 secp256k1-sys sha1 sha2 \
    subtle typenum universal-hash zakura-address zakura-bls12-381 zakura-halo2-poseidon zakura-jubjub \
    zakura-note-encryption zakura-orchard zakura-orchard-legacy zakura-pasta-curves zakura-pczt \
    zakura-primitives zakura-protocol zakura-reddsa zakura-redjubjub zakura-sapling-crypto \
    zakura-sinsemilla zakura-transparent zakura-zcash-script zcash_spec zeroize zip32 zpq-blake2-160

# --- Added 2026-12-11 for the chain-split audit (items from audits/nu8-chainsplits/missing.md) ---
repo zcashd-compat-zebra-v1.3.0  https://github.com/ZcashFoundation/zcashd.git zebra-compat-v1.3.0   # the zcashd-compat release Zebra's manifest pins and launches (pre-NU8; not the same tree as valargroup v1.3.0)
repo zips-valargroup             https://github.com/valargroup/zips.git                              # Valar's fork of the ZIPs, which the Zakura stack was specified against. PR heads are not fetched by `repo`: run  git -C targets/nu8/zips-valargroup fetch origin '+refs/pull/*/head:refs/remotes/pr/*'
doc  zip-0239.pr1553-nu8-fixes.rst    $RAW/zcash/zips/nu8-fixes/zips/zip-0239.rst              # zips#1553 (identical to main when fetched 2026-12-11)
doc  zip-0317.pr1553-nu8-fixes.rst    $RAW/zcash/zips/nu8-fixes/zips/zip-0317.rst              # zips#1553 (identical to main when fetched 2026-12-11)
doc  bitcoin-wiki-script.mediawiki    "https://en.bitcoin.it/w/index.php?title=Script&action=raw"   # Bitcoin Script reference: the legacy opcode semantics ZIP 273 inherits and no Zcash document specifies
# Crates no lockfile of a listed workspace resolves, fetched by hand from static.crates.io into deps/:
#   zpq-blake2-160 0.4.0-rc.1 and 0.3.0 (earlier Bonsai revisions), zakura-proofs 7.0.0-alpha.8,
#   zakura-assets 0.3659787.0 (Zakura's embedded frontier and checkpoint data), reed-solomon-simd 3.1.0 (BPv1 block reconstruction).
#   rust_deps has no way to name a single crate version yet.

finish
