#!/usr/bin/env bash
# Copyright 2026 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

set -euo pipefail
set -x

PREFIX="$1"
DEPS="$2"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null && pwd)"

if [[ "${_3PP_PLATFORM:-}" != "linux-amd64" ]]; then
  echo "Unsupported _3PP_PLATFORM for anneal: ${_3PP_PLATFORM:-}" >&2
  exit 1
fi

TARGET="x86_64-unknown-linux-gnu"
SYSROOT="${DEPS}"
WORK_ROOT="$(mktemp -d)"
trap 'rm -rf "${WORK_ROOT}"' EXIT

# Verified static.rust-lang.org/dist/2026-05-31 SHA-256 digests.
RUSTC_TGZ="rustc-nightly-${TARGET}.tar.gz"
STD_TGZ="rust-std-nightly-${TARGET}.tar.gz"
DEV_TGZ="rustc-dev-nightly-${TARGET}.tar.gz"
CARGO_TGZ="cargo-nightly-${TARGET}.tar.gz"

sha256sum -c - <<EOF
c57dd5dc0d0bc85d59dca541f20cf04250e9b2f210550ce1425e97b401714131  ${RUSTC_TGZ}
7c8dfe8019cf0d340195c61f36f0210a9e2cf267107e96ef903d0d9184a3e1c5  ${STD_TGZ}
a114ca5cd99072a9fc59df5d2e5cf081636c04818f4af5dba81f9054da4fd39e  ${DEV_TGZ}
4301d35467eeb494034ecfa9136b5febbb7c79b765c79239517cb09f38dd95dc  ${CARGO_TGZ}
EOF

# Unpack pinned nightly-2026-05-31 components into an isolated staging root.
NIGHTLY_STAGE="${WORK_ROOT}/nightly"
mkdir -p "${NIGHTLY_STAGE}"
tar -xzf "${RUSTC_TGZ}" -C "${NIGHTLY_STAGE}" --strip-components=2 "rustc-nightly-${TARGET}/rustc"
tar -xzf "${STD_TGZ}" -C "${NIGHTLY_STAGE}" --strip-components=2 "rust-std-nightly-${TARGET}/rust-std-${TARGET}"
tar -xzf "${DEV_TGZ}" -C "${NIGHTLY_STAGE}" --strip-components=2 "rustc-dev-nightly-${TARGET}/rustc-dev"
tar -xzf "${CARGO_TGZ}" -C "${NIGHTLY_STAGE}" --strip-components=2 "cargo-nightly-${TARGET}/cargo"

# Extract upstream Rust COPYRIGHT / LICENSE-MIT files for attribution. (Rust's
# LICENSE-APACHE is the same Apache-2.0 text as Anneal's.)
RUST_LIC_DIR="${WORK_ROOT}/rust-licenses"
mkdir -p "${RUST_LIC_DIR}"
tar -xzf "${RUSTC_TGZ}" -C "${RUST_LIC_DIR}" --strip-components=1 \
  "rustc-nightly-${TARGET}/COPYRIGHT" \
  "rustc-nightly-${TARGET}/LICENSE-MIT"

# Unpack Anneal sources (`google/zerocopy` full archive OR Copybara `anneal/` projection).
SRC_STAGE="${WORK_ROOT}/src"
mkdir -p "${SRC_STAGE}"
tar -xzf "zerocopy-anneal.tar.gz" -C "${SRC_STAGE}"
if [[ -f "${SRC_STAGE}/anneal/Cargo.toml" ]]; then
  ANNEAL_DIR="${SRC_STAGE}/anneal"
elif [[ -f "${SRC_STAGE}/Cargo.toml" ]]; then
  ANNEAL_DIR="${SRC_STAGE}"
else
  echo "Could not locate Anneal Cargo.toml inside zerocopy-anneal.tar.gz" >&2
  exit 1
fi

# Locate Fuchsia clang's static libunwind.a and synthesize a build-time linker shim
# so pinned nightly rustc_private builds satisfy rustc's `-lgcc_s` against
# Fuchsia's glibc 2.18 sysroot without leaking host libgcc_s.so.1 (GLIBC_2.35).
CLANG_BIN="$(command -v clang)"
CLANG_ROOT="$(cd "$(dirname "${CLANG_BIN}")/.." && pwd)"
LIBUNWIND_A="${CLANG_ROOT}/lib/${TARGET}/libunwind.a"
if [[ ! -f "${LIBUNWIND_A}" ]]; then
  echo "Could not locate static libunwind.a at ${LIBUNWIND_A}" >&2
  exit 1
fi

SHIM_DIR="${WORK_ROOT}/gcc_s_shim"
mkdir -p "${SHIM_DIR}"
cp "${LIBUNWIND_A}" "${SHIM_DIR}/libunwind.a"
ln -sf "libunwind.a" "${SHIM_DIR}/libgcc_s.a"
printf 'INPUT(-l:libunwind.a)\n' > "${SHIM_DIR}/libgcc_s.so"
cat > "${SHIM_DIR}/cc" <<EOF
#!/usr/bin/env bash
exec "${CLANG_BIN}" --target="${TARGET}" --sysroot="${SYSROOT}" -fuse-ld=lld -L"${SHIM_DIR}" "\$@"
EOF
chmod +x "${SHIM_DIR}/cc"

export CARGO_HOME="${WORK_ROOT}/cargo_home"
mkdir -p "${CARGO_HOME}"
export CC="clang"
export CXX="clang++"
export AR="llvm-ar"
export RANLIB="llvm-ranlib"
export NM="llvm-nm"
export "CFLAGS_${TARGET//-/_}=--target=${TARGET} --sysroot=${SYSROOT}"
export "CXXFLAGS_${TARGET//-/_}=--target=${TARGET} --sysroot=${SYSROOT}"

# Build `cargo-anneal` (`--no-default-features`, which keeps its closure pure
# Rust) and `anneal-rustc-capture` with the pinned `nightly-2026-05-31` +
# `rustc-dev`, sharing one target dir so common crates are built once.
# `-L${NIGHTLY_STAGE}/lib` lets `--target ${TARGET}` resolve
# `libLLVM-22-rust-1.98.0-nightly.so` alongside the `rustc-dev` libraries, and
# `RUNPATH=$ORIGIN/../lib` is embedded at link time so runtime resolution is
# relocatable without `patchelf` or `LD_LIBRARY_PATH`.
TARGET_DIR="${WORK_ROOT}/target"
build_with_nightly() {
  (
    cd "${ANNEAL_DIR}"
    env \
      -u CARGO_TARGET_X86_64_UNKNOWN_LINUX_GNU_RUSTFLAGS \
      -u CARGO_ENCODED_RUSTFLAGS \
      CARGO_TARGET_X86_64_UNKNOWN_LINUX_GNU_LINKER="${SHIM_DIR}/cc" \
      PATH="${NIGHTLY_STAGE}/bin:${PATH}" \
      LD_LIBRARY_PATH="${NIGHTLY_STAGE}/lib${LD_LIBRARY_PATH:+:${LD_LIBRARY_PATH}}" \
      RUSTC="${NIGHTLY_STAGE}/bin/rustc" \
      CARGO_TARGET_DIR="${TARGET_DIR}" \
      RUSTFLAGS="-C linker=${SHIM_DIR}/cc -C link-arg=-L${NIGHTLY_STAGE}/lib -C link-arg=-Wl,-rpath,\$ORIGIN/../lib" \
      "${NIGHTLY_STAGE}/bin/cargo" build --release --locked --target "${TARGET}" "$@"
  )
}
build_with_nightly -p cargo-anneal --no-default-features
build_with_nightly -p anneal-rustc-capture

# Assemble the package root, which also serves as the `--sysroot`.
#    Exclude `rustc-dev` (~630 MiB build-only), `cargo`, `share/doc`, and `rustdoc`.
mkdir -p "${PREFIX}/bin" "${PREFIX}/lib/rustlib/${TARGET}/lib"
cp "${TARGET_DIR}/${TARGET}/release/cargo-anneal" "${PREFIX}/bin/cargo-anneal"
cp "${TARGET_DIR}/${TARGET}/release/anneal-rustc-capture" "${PREFIX}/bin/anneal-rustc-capture"
cp -a "${NIGHTLY_STAGE}/bin/rustc" "${PREFIX}/bin/rustc"

# Copy runtime compiler DSOs (`librustc_driver-*.so` + `libLLVM*.so*`), preserving symlinks.
for dso in "${NIGHTLY_STAGE}/lib"/librustc_driver-*.so "${NIGHTLY_STAGE}/lib"/libLLVM*.so*; do
  if [[ -e "${dso}" || -L "${dso}" ]]; then
    cp -a "${dso}" "${PREFIX}/lib/"
  fi
done

# Copy only `rust-std` target rlibs/DSOs (unpack freshly from STD_TGZ so zero
# `rustc-dev` metadata/rlibs leak into the runtime sysroot).
tar -xzf "${STD_TGZ}" -C "${PREFIX}/lib/rustlib/${TARGET}/lib" \
  --strip-components=6 \
  "rust-std-nightly-${TARGET}/rust-std-${TARGET}/lib/rustlib/${TARGET}/lib"

# Combine Anneal + pinned Rust toolchain license notices.
{
  cat "${ANNEAL_DIR}/LICENSE-MIT"
  printf '\n================================================================================\n\n'
  cat "${ANNEAL_DIR}/LICENSE-APACHE"
  printf '\n================================================================================\n\n'
  cat "${ANNEAL_DIR}/LICENSE-BSD"
  printf '\n================================================================================\n'
  printf 'Bundled Rust 1.98.0-nightly runtime sysroot (2026-05-31):\n\n'
  cat "${RUST_LIC_DIR}/COPYRIGHT"
  printf '\n================================================================================\n\n'
  cat "${RUST_LIC_DIR}/LICENSE-MIT"
} > "${PREFIX}/LICENSE"

sed -e 's|@VERSION@|'"${_3PP_VERSION}"'|g' \
  "${SCRIPT_DIR}/README.fuchsia.template" > "${PREFIX}/README.fuchsia"

# cargo-anneal needs glibc 2.18, so verify.sh can't run it in 3pp's CentOS 7
# verify container; smoke test it here with a cleared environment instead.
env -i PATH="/usr/bin:/bin" HOME="${WORK_ROOT}" TMPDIR="${WORK_ROOT}" \
  "${PREFIX}/bin/cargo-anneal" --version
