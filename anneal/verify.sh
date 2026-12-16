#!/usr/bin/env bash
# Copyright 2026 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

set -euo pipefail
set -x

if [[ "${_3PP_PLATFORM:-}" != "${_3PP_TOOL_PLATFORM:-}" ]]; then
  echo "Skipping execution on cross-compiled artifact (${_3PP_PLATFORM:-} on ${_3PP_TOOL_PLATFORM:-})."
  exit 0
fi

PKG="$1"
UNPACKED="$(mktemp -d)"
trap 'rm -rf "${UNPACKED}"' EXIT

unzip -q "${PKG}" -d "${UNPACKED}"

ROOT="${UNPACKED}"
BIN_DIR="${ROOT}/bin"
LIB_DIR="${ROOT}/lib"
RUSTLIB_DIR="${LIB_DIR}/rustlib/x86_64-unknown-linux-gnu/lib"

chmod +x "${BIN_DIR}/cargo-anneal" "${BIN_DIR}/anneal-rustc-capture" "${BIN_DIR}/rustc"

# 1. Verify the runtime closure and the absence of rustc-dev artifacts.
for f in LICENSE README.fuchsia bin/cargo-anneal bin/anneal-rustc-capture bin/rustc; do
  if [[ ! -f "${ROOT}/${f}" ]]; then
    echo "Missing expected package entry: ${f}" >&2
    exit 1
  fi
done

if ! compgen -G "${LIB_DIR}/librustc_driver-*.so" >/dev/null; then
  echo "Missing librustc_driver-*.so under ${LIB_DIR}" >&2
  exit 1
fi
if ! compgen -G "${LIB_DIR}/libLLVM*.so*" >/dev/null; then
  echo "Missing libLLVM*.so* under ${LIB_DIR}" >&2
  exit 1
fi
if [[ ! -d "${RUSTLIB_DIR}" ]]; then
  echo "Missing rust-std sysroot lib dir: ${RUSTLIB_DIR}" >&2
  exit 1
fi
if compgen -G "${RUSTLIB_DIR}/librustc_driver-*.rlib" >/dev/null; then
  echo "Unexpected rustc-dev artifacts found in runtime sysroot ${RUSTLIB_DIR}" >&2
  exit 1
fi

# 2. Verify ELF RUNPATH ($ORIGIN/../lib) and glibc portability (<= 2.18), including
#    the DSOs that anneal-rustc-capture loads at runtime.
READELF_BIN=""
if command -v readelf >/dev/null 2>&1; then
  READELF_BIN="readelf"
elif command -v llvm-readelf >/dev/null 2>&1; then
  READELF_BIN="llvm-readelf"
fi
if [[ -z "${READELF_BIN}" ]]; then
  echo "Neither readelf nor llvm-readelf found in PATH" >&2
  exit 1
fi

for bin in "${BIN_DIR}/anneal-rustc-capture" "${BIN_DIR}/rustc"; do
  "${READELF_BIN}" -d "${bin}" | grep -E 'R(UN)?PATH.*\$ORIGIN/\.\./lib'
done

python3 - "${READELF_BIN}" \
  "${BIN_DIR}/cargo-anneal" \
  "${BIN_DIR}/anneal-rustc-capture" \
  "${BIN_DIR}/rustc" \
  "${LIB_DIR}"/librustc_driver-*.so \
  "${LIB_DIR}"/libLLVM*.so* \
  "${RUSTLIB_DIR}"/libstd-*.so <<'PYEOF'
import re, subprocess, sys
readelf = sys.argv[1]
for path in sys.argv[2:]:
    with open(path, "rb") as f:
        if f.read(4) != b"\x7fELF":
            continue
    out = subprocess.check_output([readelf, "-V", path], universal_newlines=True, stderr=subprocess.DEVNULL)
    vers = [tuple(int(x) for x in m.split(".")) for m in re.findall(r"GLIBC_(\d+\.\d+)", out)]
    max_v = max(vers) if vers else (0, 0)
    print(f"{path}: max GLIBC={'.'.join(map(str, max_v))}")
    if max_v > (2, 18):
        raise SystemExit(f"{path} exceeds GLIBC_2.18 portability floor: {max_v}")
PYEOF

# 3. Verify hermetic execution with a cleared environment. This runs in 3pp's
#    CentOS 7 (glibc 2.17) verify container, so it only runs the binaries that
#    need at most glibc 2.17. cargo-anneal links against the glibc 2.18 sysroot
#    (for std's weak `__cxa_thread_atexit_impl` reference), so install.sh smoke
#    tests it on the build host instead.
SMOKE_HOME="${UNPACKED}/smoke_home"
SMOKE_TMP="${UNPACKED}/smoke_tmp"
SMOKE_CRATE="${UNPACKED}/smoke_crate"
SMOKE_OUT="${UNPACKED}/smoke_cap"
mkdir -p "${SMOKE_HOME}" "${SMOKE_TMP}" "${SMOKE_CRATE}"

cat > "${SMOKE_CRATE}/lib.rs" <<'EOF'
pub fn zero(x: u32) -> u32 {
    x - x
}
EOF

RUSTC_VER="$(env -i PATH="/usr/bin:/bin" HOME="${SMOKE_HOME}" TMPDIR="${SMOKE_TMP}" \
  "${BIN_DIR}/rustc" --version --verbose)"
echo "${RUSTC_VER}"
echo "${RUSTC_VER}" | grep -q "1.98.0-nightly"
echo "${RUSTC_VER}" | grep -q "f8a08b688cbe60acc386ed1fbd1b7cbaaf5576b1"

CAP_JSON="$(env -i PATH="/usr/bin:/bin" HOME="${SMOKE_HOME}" TMPDIR="${SMOKE_TMP}" \
  "${BIN_DIR}/anneal-rustc-capture" capture \
  --crate-root "${SMOKE_CRATE}/lib.rs" \
  --crate-name "smoke_scalar" \
  --crate-type "lib" \
  --edition "2024" \
  --target "x86_64-unknown-linux-gnu" \
  --sysroot "${ROOT}" \
  --source-file "${SMOKE_CRATE}/lib.rs" \
  --out-dir "${SMOKE_OUT}" \
  --select "zero")"
echo "${CAP_JSON}"
echo "${CAP_JSON}" | grep -q '"status":"captured"'

# 4. Verify directory-preserving Bazel runfiles symlink layout (`$ORIGIN/../lib` + residency).
RF_ROOT="${UNPACKED}/runfiles_smoke/pkg"
python3 - "${ROOT}" "${RF_ROOT}" <<'PYEOF'
import os, sys
src_root, dst_root = sys.argv[1], sys.argv[2]
for sub in ("bin", "lib"):
    for cur, _, files in os.walk(os.path.join(src_root, sub)):
        rel = os.path.relpath(cur, src_root)
        ddir = os.path.join(dst_root, rel)
        os.makedirs(ddir, exist_ok=True)
        for fn in files:
            sp = os.path.join(cur, fn)
            dp = os.path.join(ddir, fn)
            if os.path.islink(sp):
                os.symlink(os.readlink(sp), dp)
            else:
                os.symlink(os.path.relpath(sp, ddir), dp)
PYEOF

RF_CAP_OUT="${UNPACKED}/smoke_cap_rf"
RF_JSON="$(env -i PATH="/usr/bin:/bin" HOME="${SMOKE_HOME}" TMPDIR="${SMOKE_TMP}" \
  "${RF_ROOT}/bin/anneal-rustc-capture" capture \
  --crate-root "${SMOKE_CRATE}/lib.rs" \
  --crate-name "smoke_scalar" \
  --crate-type "lib" \
  --edition "2024" \
  --target "x86_64-unknown-linux-gnu" \
  --sysroot "${RF_ROOT}" \
  --source-file "${SMOKE_CRATE}/lib.rs" \
  --out-dir "${RF_CAP_OUT}" \
  --select "zero")"
echo "${RF_JSON}"
echo "${RF_JSON}" | grep -q '"status":"captured"'
