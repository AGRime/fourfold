#!/usr/bin/env bash
#
# Everything needed to audit Zcash, cloned into targets/zcash/. Safe to re-run:
# existing repos are fetched and fast-forwarded. See scripts/ecosystem-lib.sh.
#
# Converted from the original Zcash clone script and not yet re-checked against
# upstream; run /audit-ecosystem-update zcash to bring it up to date.
source "$(dirname "$0")/../../scripts/ecosystem-lib.sh"

# --- Core protocol / consensus ---
repo zcash                     https://github.com/zcash/zcash.git                              # zcashd (C++ full node)
repo zebra                     https://github.com/ZcashFoundation/zebra.git                    # Zebra (Rust full node)
repo librustzcash              https://github.com/zcash/librustzcash.git                       # core Rust crates (zcash_primitives, zcash_client_backend, ...)
repo zcash_script              https://github.com/ZcashFoundation/zcash_script.git             # Rust FFI wrapper around zcashd script
repo zips                      https://github.com/zcash/zips.git                               # Zcash Improvement Proposals / spec

# --- Shielded pool crates ---
repo sapling-crypto            https://github.com/zcash/sapling-crypto.git                     # Sapling primitives
repo orchard                   https://github.com/zcash/orchard.git                            # Orchard shielded pool
repo zcash_note_encryption     https://github.com/zcash/zcash_note_encryption.git              # note encryption (Sapling/Orchard)
repo incrementalmerkletree     https://github.com/zcash/incrementalmerkletree.git              # note commitment tree
repo zip32                     https://github.com/zcash/zip32.git                              # BIP32-style shielded HD derivation
repo zcash_spec                https://github.com/zcash/zcash_spec.git                         # PRF^expand domain tags + ZIP32 byte constants (consumed by orchard, sapling-crypto, librustzcash)

# --- Proving systems ---
repo halo2                     https://github.com/zcash/halo2.git                              # Halo 2 proving system (Orchard)
repo bellman                   https://github.com/zkcrypto/bellman.git                         # Bellman (Sapling Groth16)

# --- Trusted setup / MPC (Sapling Groth16 parameter ceremony) ---
repo powersoftau               https://github.com/ebfull/powersoftau.git                       # Phase 1: Powers of Tau MPC (reusable)
repo phase2                    https://github.com/ebfull/phase2.git                            # Phase 2 library (circuit-specific MPC)
repo sapling-mpc               https://github.com/zcash-hackworks/sapling-mpc.git              # Sapling Phase 2 MPC ceremony code

# --- Curves / field / group arithmetic (zcash-specific usage) ---
repo pasta_curves              https://github.com/zcash/pasta_curves.git                       # Pallas/Vesta (Halo 2)
repo bls12_381                 https://github.com/zkcrypto/bls12_381.git                       # BLS12-381 (Sapling)
repo jubjub                    https://github.com/zkcrypto/jubjub.git                          # Jubjub (Sapling)
repo ff                        https://github.com/zkcrypto/ff.git                              # finite field traits
repo group                     https://github.com/zkcrypto/group.git                           # group traits

# --- Signature schemes ---
repo redjubjub                 https://github.com/ZcashFoundation/redjubjub.git                # RedJubjub (Sapling spend auth / binding sig)
repo reddsa                    https://github.com/ZcashFoundation/reddsa.git                   # generalized RedDSA (Orchard)
repo ed25519-zebra             https://github.com/ZcashFoundation/ed25519-zebra.git            # Ed25519 variant used by Zebra
repo frost                     https://github.com/ZcashFoundation/frost.git                    # FROST threshold signatures

# --- Light-client infrastructure ---
repo lightwalletd              https://github.com/zcash/lightwalletd.git                       # light-client backend server
repo zcash-light-client-ffi    https://github.com/zcash/zcash-light-client-ffi.git             # C FFI over librustzcash for mobile SDKs

# --- Official wallets / SDKs ---
repo zcash-android-wallet-sdk  https://github.com/zcash/zcash-android-wallet-sdk.git           # Android wallet SDK (Kotlin + Rust FFI)
repo zcash-swift-wallet-sdk    https://github.com/zcash/zcash-swift-wallet-sdk.git             # iOS wallet SDK (formerly ZcashLightClientKit)
repo zodl-android              https://github.com/zodl-inc/zodl-android.git                    # Zashi Android (formerly Electric-Coin-Company/zashi-android)
repo zodl-ios                  https://github.com/zodl-inc/zodl-ios.git                        # Zashi iOS (formerly Electric-Coin-Company/zashi-ios)

# --- Third-party wallets (widely used in the Zcash ecosystem) ---
repo zingolib                  https://github.com/zingolabs/zingolib.git                       # Zingo wallet core library
repo zingo-mobile              https://github.com/zingolabs/zingo-mobile.git                   # Zingo mobile wallet
repo zingo-pc                  https://github.com/zingolabs/zingo-pc.git                       # Zingo desktop wallet
repo ywallet                   https://github.com/hhanh00/ywallet.git                          # YWallet
repo nighthawk-wallet-android  https://github.com/nighthawk-apps/nighthawk-wallet-android.git  # Nighthawk Android
repo zecwallet-light-cli       https://github.com/adityapk00/zecwallet-light-cli.git           # ZecWallet Lite CLI (archived but still referenced)

# --- Zcash-specific deps discovered via manifest scan ---

# Zingo ecosystem (pinned by zingolib / zingo-mobile / zingo-pc)
repo infrastructure            https://github.com/zingolabs/infrastructure.git                 # zcash_local_net + zingo_test_vectors + test infra
repo zingo-common              https://github.com/zingolabs/zingo-common.git                   # zingo-netutils, shared traits (indexer_trait branch)
repo grpc_proxy                https://github.com/zingolabs/grpc_proxy.git                     # Zingo gRPC proxy
repo zaino                     https://github.com/zingolabs/zaino.git                          # Zingo indexer / lightwalletd alternative
repo zingo-regchest            https://github.com/zingolabs/zingo-regchest.git                 # regtest harness

# YWallet-specific deps + maintainer forks (hhanh00 ships modified code)
repo hhanh00-librustzcash      https://github.com/hhanh00/librustzcash.git                     # hhanh00's librustzcash fork (pinned by ywallet)
repo hhanh00-orchard           https://github.com/hhanh00/orchard.git                          # hhanh00's orchard fork (pinned by ywallet)
repo zcash-vote                https://github.com/hhanh00/zcash-vote.git                       # shielded voting (used by ywallet)
repo zcash-sync                https://github.com/hhanh00/zcash-sync.git                       # warp-sync library (used by ywallet)
repo zcash-params              https://github.com/hhanh00/zcash-params.git                     # packaged Sapling/Orchard params (used by ywallet)

# ZecWallet Lite CLI maintainer forks (adityapk00 ships modified code)
repo adityapk00-librustzcash   https://github.com/adityapk00/librustzcash.git                  # adityapk00's librustzcash fork (pinned by zecwallet-light-cli)
repo adityapk00-orchard        https://github.com/adityapk00/orchard.git                       # adityapk00's orchard fork (pinned by zecwallet-light-cli)

# iOS/Swift ecosystem deps (used by zodl-ios and zcash-swift-wallet-sdk)
repo swift-bip39               https://github.com/zcash/swift-bip39.git                        # MnemonicSwift (formerly zcash-hackworks/MnemonicSwift)
repo zcash-swift-payment-uri   https://github.com/zecdev/zcash-swift-payment-uri.git           # ZIP-321 payment URI parser (formerly pacu/zcash-swift-payment-uri)

finish
