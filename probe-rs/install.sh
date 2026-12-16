#!/bin/bash
# Copyright 2026 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

set -e
set -x
set -o pipefail

PREFIX="$1"
DEPS="$2"

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null && pwd )"

# 3pp builds Linux packages on a linux-amd64 host, so linux-arm64 must be
# cross-compiled. Map the 3pp platform to a Rust target triple.
EXE=""
case "${_3PP_PLATFORM}" in
  linux-amd64) TARGET=x86_64-unknown-linux-gnu ;;
  linux-arm64) TARGET=aarch64-unknown-linux-gnu ;;
  mac-amd64) TARGET=x86_64-apple-darwin ;;
  mac-arm64) TARGET=aarch64-apple-darwin ;;
  windows-amd64)
    TARGET=x86_64-pc-windows-msvc
    EXE=".exe"
    ;;
  *)
    echo "Unsupported platform: ${_3PP_PLATFORM}" >&2
    exit 1
    ;;
esac

if [[ "${_3PP_PLATFORM}" == linux-* ]]; then
  # Link against the Fuchsia Linux sysroot (an external_dep, installed into
  # $DEPS) so that the binary only requires an old glibc and runs on a wide
  # range of Linux hosts, for both amd64 and arm64.
  SYSROOT="${DEPS}"
  TARGET_UPPER="$(echo "${TARGET}" | tr '[:lower:]-' '[:upper:]_')"
  TARGET_LOWER="$(echo "${TARGET}" | tr '-' '_')"

  # Link with clang for both triples. Setting the linker for a triple that is
  # not being built is harmless, and covers host build scripts and proc macros
  # when cross-compiling (the bots have no system `cc` linker).
  export CARGO_TARGET_X86_64_UNKNOWN_LINUX_GNU_LINKER=clang
  export CARGO_TARGET_AARCH64_UNKNOWN_LINUX_GNU_LINKER=clang
  export "CARGO_TARGET_${TARGET_UPPER}_RUSTFLAGS=-C link-arg=--target=${TARGET} -C link-arg=--sysroot=${SYSROOT} -C link-arg=-fuse-ld=lld"

  # Dependencies such as capstone-sys and zstd-sys compile C code via the `cc`
  # crate. The 3pp bots have no system C toolchain (no `cc`, `ar`), so point
  # every tool at the LLVM tools from the clang external_tool.
  export CC=clang
  export CXX=clang++
  export AR=llvm-ar
  export RANLIB=llvm-ranlib
  export NM=llvm-nm
  # Only target code should be built against the target's sysroot.
  export "CFLAGS_${TARGET_LOWER}=--target=${TARGET} --sysroot=${SYSROOT}"
  export "CXXFLAGS_${TARGET_LOWER}=--target=${TARGET} --sysroot=${SYSROOT}"
elif [[ "${_3PP_PLATFORM}" == windows-* ]]; then
  # Git Bash on Windows 3pp bots prepends /usr/bin to PATH, which shadows
  # MSVC's link.exe with GNU coreutils /usr/bin/link.exe. Prepend the MSVC
  # HostX64/x64 bin directory to PATH and point Cargo at lld-link.exe.
  if [[ -n "${VCToolsInstallDir:-}" ]] && command -v cygpath >/dev/null 2>&1; then
    export PATH="$(cygpath -u "${VCToolsInstallDir}")bin/HostX64/x64:${PATH}"
  fi
  export CARGO_TARGET_X86_64_PC_WINDOWS_MSVC_LINKER=lld-link.exe
fi

# Build using upstream's `dist` profile (release + thin LTO), stripping debug
# info (upstream sets `debug = "line-tables-only"`, which otherwise bloats the
# binary from ~35 MB to ~155 MB; cargo-dist strips this in upstream releases).
cargo build \
  --profile dist \
  --config 'profile.dist.strip="debuginfo"' \
  --locked \
  --package probe-rs-tools \
  --target "${TARGET}"

mkdir -p "${PREFIX}/bin"
for bin in probe-rs cargo-embed cargo-flash; do
  cp "target/${TARGET}/dist/${bin}${EXE}" "${PREFIX}/bin/"
done

# Combine upstream dual MIT + Apache-2.0 license files; fail fast if either is
# missing or renamed in a future upstream release.
{
  cat "LICENSE-MIT"
  printf '\n================================================================================\n\n'
  cat "LICENSE-APACHE"
} > "${PREFIX}/LICENSE"

# Generate README.fuchsia while injecting the right version.
sed -e 's|@VERSION@|'"${_3PP_VERSION}"'|g' \
    "${SCRIPT_DIR}/README.fuchsia.template" > "${PREFIX}/README.fuchsia"
