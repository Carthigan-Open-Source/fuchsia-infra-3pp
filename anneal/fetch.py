#!/usr/bin/env python3
# Copyright 2026 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

"""3pp source fetcher for Anneal (`cargo-anneal` + `anneal-rustc-capture` + sysroot).

Sources assembled into `$CWD` (`unpack_archive` intentionally disabled):
1. `zerocopy-anneal.tar.gz`: Anneal sources from `google/zerocopy` on GoB
   (`b/588450455` / `fxrev.dev/2000540` Copybara mirror projecting `anneal/`).
2. Pinned `nightly-2026-05-31` (`1.98.0-nightly`, `f8a08b688cbe60acc386ed1fbd1b7cbaaf5576b1`)
   components (`rustc`, `rust-std`, `rustc-dev`, `cargo`), whose SHA-256
   digests `install.sh` verifies.
"""

import argparse
import json
import os
import sys

# Matches `trusted/cargo-anneal/Cargo.toml` package version + pinned nightly
# date + pinned `google/zerocopy` GoB mirror commit prefix.
_CRATE_VERSION = "0.2.0-alpha.11"
_RUST_NIGHTLY_DATE = "2026-05-31"
_ZEROCOPY_REV = "4a066db8b617374b01c9a915191a3d76803f501a"
_DEFAULT_VERSION = f"{_CRATE_VERSION}.{_RUST_NIGHTLY_DATE.replace('-', '')}.{_ZEROCOPY_REV[:12]}"

# Live Copybara mirror of `google/zerocopy:main` projecting `anneal/` (b/588450455).
_ZEROCOPY_GOB_REPO = (
    "https://fuchsia.googlesource.com/third_party/github.com/google/zerocopy"
)

# Rust target triple for each supported 3pp platform.
_PLATFORM_TRIPLES = {
    "linux-amd64": "x86_64-unknown-linux-gnu",
}


def do_latest() -> int:
    print(_DEFAULT_VERSION)
    return 0


def do_get_url(version: str, platform: str) -> int:
    if platform not in _PLATFORM_TRIPLES:
        print(f"Unsupported 3pp platform for anneal: {platform}", file=sys.stderr)
        return 1

    # Extract commit/ref from `<crate>.<YYYYMMDD>.<git_rev>` or default to pinned SHA.
    parts = version.split(".")
    rev = parts[-1] if len(parts) >= 4 and len(parts[-1]) >= 12 else _ZEROCOPY_REV
    if rev == _ZEROCOPY_REV[: len(rev)]:
        rev = _ZEROCOPY_REV

    urls = [f"{_ZEROCOPY_GOB_REPO}/+archive/{rev}.tar.gz"]
    names = ["zerocopy-anneal.tar.gz"]

    triple = _PLATFORM_TRIPLES[platform]
    base_url = f"https://static.rust-lang.org/dist/{_RUST_NIGHTLY_DATE}"
    for comp in ("rustc", "rust-std", "rustc-dev", "cargo"):
        fn = f"{comp}-nightly-{triple}.tar.gz"
        urls.append(f"{base_url}/{fn}")
        names.append(fn)

    manifest = {
        "url": urls,
        "name": names,
        "ext": ".tar.gz",
    }
    print(json.dumps(manifest))
    return 0


def main() -> int:
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(dest="cmd", required=True)
    sub.add_parser("latest")
    sub.add_parser("get_url")
    opts = ap.parse_args()
    if opts.cmd == "latest":
        return do_latest()
    if opts.cmd == "get_url":
        return do_get_url(os.environ["_3PP_VERSION"], os.environ["_3PP_PLATFORM"])
    return 1


if __name__ == "__main__":
    sys.exit(main())
