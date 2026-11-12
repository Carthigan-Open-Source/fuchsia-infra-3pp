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

# 3pp builds every platform on a linux-amd64 host, so linux-arm64 must be
# cross-compiled. Map the 3pp platform to a Rust target triple.
EXE=""
case "${_3PP_PLATFORM}" in
  linux-amd64) TARGET=x86_64-unknown-linux-gnu ;;
  linux-arm64)
    TARGET=aarch64-unknown-linux-gnu
    # Build jemalloc for 64 KiB pages so the binary also runs on aarch64
    # kernels with 64K pages (it still works with 4K pages). Upstream pyrefly
    # release builds set this too; without it the binary segfaults there.
    export JEMALLOC_SYS_WITH_LG_PAGE=16
    ;;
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

  # Some dependencies (blake3, zstd-sys, tikv-jemalloc-sys) compile C code
  # via the `cc` crate. The 3pp bots have no system C toolchain (no `cc`,
  # `ar`), so point every tool at the LLVM tools from the clang external_tool.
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

cargo build --release --bin pyrefly --target "${TARGET}"

mkdir -p "$PREFIX/bin"
cp "target/${TARGET}/release/pyrefly${EXE}" "${PREFIX}/bin/"

cp "LICENSE" "${PREFIX}/LICENSE"

# Generate README.fuchsia while injecting the right version.
sed -e 's|@VERSION@|'"${_3PP_VERSION}"'|g' \
    "${SCRIPT_DIR}"/README.fuchsia.template > "${PREFIX}/README.fuchsia"
