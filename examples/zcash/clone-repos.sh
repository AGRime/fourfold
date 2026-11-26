#!/usr/bin/env bash
set -euo pipefail

mkdir -p targets
cd targets

# --- Core protocol / consensus ---
git clone https://github.com/zcash/zcash.git                              # zcashd (C++ full node)
git clone https://github.com/ZcashFoundation/zebra.git                    # Zebra (Rust full node)
git clone https://github.com/zcash/librustzcash.git                       # core Rust crates (zcash_primitives, zcash_client_backend, ...)
git clone https://github.com/ZcashFoundation/zcash_script.git             # Rust FFI wrapper around zcashd script
git clone https://github.com/zcash/zips.git                               # Zcash Improvement Proposals / spec

# --- Shielded pool crates ---
git clone https://github.com/zcash/sapling-crypto.git                     # Sapling primitives
git clone https://github.com/zcash/orchard.git                            # Orchard shielded pool
git clone https://github.com/zcash/zcash_note_encryption.git              # note encryption (Sapling/Orchard)
git clone https://github.com/zcash/incrementalmerkletree.git              # note commitment tree
git clone https://github.com/zcash/zip32.git                              # BIP32-style shielded HD derivation
git clone https://github.com/zcash/zcash_spec.git                         # PRF^expand domain tags + ZIP32 byte constants (consumed by orchard, sapling-crypto, librustzcash)

# --- Proving systems ---
git clone https://github.com/zcash/halo2.git                              # Halo 2 proving system (Orchard)
git clone https://github.com/zkcrypto/bellman.git                         # Bellman (Sapling Groth16)

# --- Trusted setup / MPC (Sapling Groth16 parameter ceremony) ---
git clone https://github.com/ebfull/powersoftau.git                       # Phase 1: Powers of Tau MPC (reusable)
git clone https://github.com/ebfull/phase2.git                            # Phase 2 library (circuit-specific MPC)
git clone https://github.com/zcash-hackworks/sapling-mpc.git              # Sapling Phase 2 MPC ceremony code

# --- Curves / field / group arithmetic (zcash-specific usage) ---
git clone https://github.com/zcash/pasta_curves.git                       # Pallas/Vesta (Halo 2)
git clone https://github.com/zkcrypto/bls12_381.git                       # BLS12-381 (Sapling)
git clone https://github.com/zkcrypto/jubjub.git                          # Jubjub (Sapling)
git clone https://github.com/zkcrypto/ff.git                              # finite field traits
git clone https://github.com/zkcrypto/group.git                           # group traits

# --- Signature schemes ---
git clone https://github.com/ZcashFoundation/redjubjub.git                # RedJubjub (Sapling spend auth / binding sig)
git clone https://github.com/ZcashFoundation/reddsa.git                   # generalized RedDSA (Orchard)
git clone https://github.com/ZcashFoundation/ed25519-zebra.git            # Ed25519 variant used by Zebra
git clone https://github.com/ZcashFoundation/frost.git                    # FROST threshold signatures

# --- Light-client infrastructure ---
git clone https://github.com/zcash/lightwalletd.git                       # light-client backend server
git clone https://github.com/zcash/zcash-light-client-ffi.git             # C FFI over librustzcash for mobile SDKs

# --- Official wallets / SDKs ---
git clone https://github.com/zcash/zcash-android-wallet-sdk.git           # Android wallet SDK (Kotlin + Rust FFI)
git clone https://github.com/zcash/zcash-swift-wallet-sdk.git             # iOS wallet SDK (formerly ZcashLightClientKit)
git clone https://github.com/zodl-inc/zodl-android.git                    # Zashi Android (formerly Electric-Coin-Company/zashi-android)
git clone https://github.com/zodl-inc/zodl-ios.git                        # Zashi iOS (formerly Electric-Coin-Company/zashi-ios)

# --- Third-party wallets (widely used in the Zcash ecosystem) ---
git clone https://github.com/zingolabs/zingolib.git                       # Zingo wallet core library
git clone https://github.com/zingolabs/zingo-mobile.git                   # Zingo mobile wallet
git clone https://github.com/zingolabs/zingo-pc.git                       # Zingo desktop wallet
git clone https://github.com/hhanh00/ywallet.git                          # YWallet
git clone https://github.com/nighthawk-apps/nighthawk-wallet-android.git  # Nighthawk Android
git clone https://github.com/adityapk00/zecwallet-light-cli.git           # ZecWallet Lite CLI (archived but still referenced)

# --- Zcash-specific deps discovered via manifest scan ---

# Zingo ecosystem (pinned by zingolib / zingo-mobile / zingo-pc)
git clone https://github.com/zingolabs/infrastructure.git                 # zcash_local_net + zingo_test_vectors + test infra
git clone https://github.com/zingolabs/zingo-common.git                   # zingo-netutils, shared traits (indexer_trait branch)
git clone https://github.com/zingolabs/grpc_proxy.git                     # Zingo gRPC proxy
git clone https://github.com/zingolabs/zaino.git                          # Zingo indexer / lightwalletd alternative
git clone https://github.com/zingolabs/zingo-regchest.git                 # regtest harness

# YWallet-specific deps + maintainer forks (hhanh00 ships modified code)
git clone https://github.com/hhanh00/librustzcash.git     hhanh00-librustzcash     # hhanh00's librustzcash fork (pinned by ywallet)
git clone https://github.com/hhanh00/orchard.git          hhanh00-orchard          # hhanh00's orchard fork (pinned by ywallet)
git clone https://github.com/hhanh00/zcash-vote.git                                # shielded voting (used by ywallet)
git clone https://github.com/hhanh00/zcash-sync.git                                # warp-sync library (used by ywallet)
git clone https://github.com/hhanh00/zcash-params.git                              # packaged Sapling/Orchard params (used by ywallet)

# ZecWallet Lite CLI maintainer forks (adityapk00 ships modified code)
git clone https://github.com/adityapk00/librustzcash.git  adityapk00-librustzcash  # adityapk00's librustzcash fork (pinned by zecwallet-light-cli)
git clone https://github.com/adityapk00/orchard.git       adityapk00-orchard       # adityapk00's orchard fork (pinned by zecwallet-light-cli)

# iOS/Swift ecosystem deps (used by zodl-ios and zcash-swift-wallet-sdk)
git clone https://github.com/zcash/swift-bip39.git                        # MnemonicSwift (formerly zcash-hackworks/MnemonicSwift)
git clone https://github.com/zecdev/zcash-swift-payment-uri.git           # ZIP-321 payment URI parser (formerly pacu/zcash-swift-payment-uri)
