#!/usr/bin/env bash
#
# Helpers for ecosystems/<name>/clone.sh. Source this file, then call:
#
#   repo  <dir> <url> [<ref>]    clone <url> into targets/<eco>/<dir>, or fetch and update it.
#                                <ref> is a branch to track, or a tag or commit to pin;
#                                without it the repo tracks its default branch.
#   doc   <file> <url>           download a spec document into targets/<eco>/specs/<file>.
#                                If the host refuses, try the Internet Archive's copy; if
#                                that fails too, keep a copy already saved there by hand.
#                                PDFs also get a .txt conversion beside them.
#   rust_deps <dir> <crate>...   copy each named crate, at every version <dir>'s Cargo.lock
#                                pins, into targets/<eco>/deps/<crate>-<version>/.
#   finish                       print a summary; exit 1 if anything failed.
#
# <eco> is the name of the directory holding the clone.sh that sourced this file.
# Safe to re-run. Nothing is discarded: a repo with uncommitted changes, or one
# whose branch can't fast-forward, is reported and left as it is.

set -uo pipefail

FOURFOLD_ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
ECO=${FOURFOLD_ECOSYSTEM:-$(basename -- "$(cd -- "$(dirname -- "${BASH_SOURCE[1]}")" && pwd)")}
TARGET_DIR="$FOURFOLD_ROOT/targets/$ECO"
mkdir -p "$TARGET_DIR"

_failures=()
_fail() { echo "FAIL   $*" >&2; _failures+=("$*"); }

# Check out <ref>, or the default branch, and fast-forward it to origin.
_update_checkout() {
    local dir=$1 path=$2 ref=$3 branch
    if [ -z "$ref" ]; then
        branch=$(git -C "$path" symbolic-ref -q --short refs/remotes/origin/HEAD 2>/dev/null) \
            || { git -C "$path" remote set-head origin -a >/dev/null 2>&1;
                 branch=$(git -C "$path" symbolic-ref -q --short refs/remotes/origin/HEAD 2>/dev/null); } \
            || { _fail "$dir: can't tell the default branch"; return; }
        branch=${branch#origin/}
    elif git -C "$path" show-ref -q --verify "refs/remotes/origin/$ref"; then
        branch=$ref
    else
        git -C "$path" -c advice.detachedHead=false checkout -q "$ref" 2>/dev/null \
            || _fail "$dir: no branch, tag or commit named $ref"
        return
    fi
    if ! git -C "$path" checkout -q "$branch" 2>/dev/null \
       && ! git -C "$path" checkout -q -b "$branch" --track "origin/$branch"; then
        _fail "$dir: can't check out $branch"; return
    fi
    git -C "$path" merge -q --ff-only "origin/$branch" 2>/dev/null \
        || _fail "$dir: $branch has diverged from origin/$branch; left as it is"
}

repo() {
    local dir=$1 url=$2 ref=${3:-} path="$TARGET_DIR/$1" have
    if [ ! -e "$path" ]; then
        echo "clone  $dir"
        git clone -q -- "$url" "$path" || { _fail "$dir: clone of $url failed"; return; }
    elif [ ! -d "$path/.git" ]; then
        _fail "$dir: $path exists but is not a git repo"; return
    else
        have=$(git -C "$path" remote get-url origin 2>/dev/null || true)
        [ "$have" = "$url" ] || echo "warn   $dir: origin is $have, clone.sh says $url"
        if [ -n "$(git -C "$path" status --porcelain)" ]; then
            _fail "$dir: has uncommitted changes; left as it is"; return
        fi
        echo "fetch  $dir"
        git -C "$path" fetch -q --tags origin || { _fail "$dir: fetch failed"; return; }
    fi
    _update_checkout "$dir" "$path" "$ref"
}

# Download <url> to <out>; a PDF must really be a PDF (bot challenges return HTML with a 200).
_fetch() {
    local url=$1 out=$2 tmp="$2.part"
    curl -fsSL --max-time 120 -o "$tmp" -- "$url" 2>/dev/null || { rm -f -- "$tmp"; return 1; }
    case "$out" in
        *.pdf) [ "$(head -c 5 -- "$tmp")" = "%PDF-" ] || { rm -f -- "$tmp"; return 1; } ;;
    esac
    mv -- "$tmp" "$out"
}

doc() {
    local file=$1 url=$2 dir="$TARGET_DIR/specs" out
    mkdir -p "$dir"; out="$dir/$file"
    if _fetch "$url" "$out"; then
        echo "doc    specs/$file"
    elif _fetch "https://web.archive.org/web/2id_/$url" "$out"; then
        # Some hosts (eprint.iacr.org) refuse scripted downloads; the Internet Archive keeps a copy.
        echo "doc    specs/$file (from the Internet Archive; $url refused the download)"
    elif [ -s "$out" ]; then
        echo "have   specs/$file (download failed; keeping the copy already here)"
    else
        _fail "specs/$file: could not download $url, and the Internet Archive has no copy. Save it by hand as $out"
        return
    fi
    case "$file" in
        *.pdf)
            if command -v pdftotext >/dev/null; then
                pdftotext -layout "$out" "${out%.pdf}.txt" || _fail "specs/$file: pdftotext failed"
            else
                _fail "specs/$file: pdftotext not installed, no .txt made"
            fi ;;
    esac
}

rust_deps() {
    local dir=$1; shift
    local ws="$TARGET_DIR/$dir" meta rows ver manifest dest c
    if [ ! -f "$ws/Cargo.toml" ]; then _fail "rust_deps: no Cargo.toml in $dir"; return; fi
    if ! command -v cargo >/dev/null || ! command -v jq >/dev/null; then
        _fail "rust_deps $dir: needs cargo and jq"; return
    fi
    # --locked: read the versions the target pins, and never rewrite its Cargo.lock.
    meta=$(cd -- "$ws" && cargo metadata --format-version 1 --locked 2>/dev/null) \
        || { _fail "rust_deps $dir: cargo metadata --locked failed (missing or stale Cargo.lock?)"; return; }
    mkdir -p "$TARGET_DIR/deps"
    for c in "$@"; do
        rows=$(jq -r --arg n "$c" '.packages[] | select(.name == $n and .source != null) | "\(.version)\t\(.manifest_path)"' <<<"$meta")
        if [ -z "$rows" ]; then _fail "rust_deps $dir: $c is not a dependency"; continue; fi
        while IFS=$'\t' read -r ver manifest; do
            dest="$TARGET_DIR/deps/$c-$ver"
            if [ -d "$dest" ]; then echo "have   deps/$c-$ver"; continue; fi
            echo "copy   deps/$c-$ver"
            cp -R -- "$(dirname -- "$manifest")" "$dest" || _fail "deps/$c-$ver: copy failed"
        done <<<"$rows"
    done
}

finish() {
    echo
    if [ ${#_failures[@]} -eq 0 ]; then
        echo "ecosystem $ECO: done ($TARGET_DIR)"
        exit 0
    fi
    echo "ecosystem $ECO: ${#_failures[@]} problem(s):" >&2
    printf '  %s\n' "${_failures[@]}" >&2
    exit 1
}
