# Copyright 2026 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

# Initial scope targets linux-amd64 only:
#   - `anneal-rustc-capture` `verify_driver_residency` fails closed on non-Linux
#     (`identity.rs`, requires `/proc/self/maps`).
#   - `anneal-rustc-capture` `lib.rs` currently admits `--target x86_64-unknown-linux-gnu`.
# mac-amd64 / mac-arm64 (and linux-arm64) can be added once upstream Anneal lifts
# those OS/target restrictions.
create {
  platform_re: "linux-amd64"

  source {
    # Multi-archive fetcher: `google/zerocopy` GoB Copybara mirror (b/588450455)
    # plus pinned `nightly-2026-05-31` (`rustc 1.98.0-nightly f8a08b688`)
    # components (`rustc`, `rust-std`, `rustc-dev`, `cargo`).
    script { name: "fetch.py" }
  }

  build {
    # Keep repeated tool/dep fields in one create block because `support_3pp`
    # merges repeated fields via dict.update (overwrite, not append).
    external_tool: "fuchsia/third_party/clang/${platform}@git_revision:af6388c513b2fa42aeb09f3aaf4d42742858223d"

    # Linux sysroot (glibc 2.18) so binaries run across Fuchsia Linux hosts
    # and Swarming bots. Paired with a build-time static `libunwind.a` shim so
    # pinned nightly rustc_private builds do not link host `libgcc_s.so.1`.
    external_dep: "fuchsia/third_party/sysroot/linux@git_revision:1d35e3be9be587ed0de81ea4208be7cc01a7748c"

    install: ["install.sh"]

    # Fuchsia clang requires glibc >= 2.18, newer than the
    # default CentOS 7 3pp docker image.
    no_docker_env: true
  }

  package {
    version_file: ".versions/anneal.version"
  }

  verify {
    test: ["verify.sh"]
  }
}

upload {}
