#!/bin/bash
# Copyright 2026 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

set -euxo pipefail

PREFIX="$1"
# $2 is the deps prefix (unused: checkpolicy has no external_dep libraries).

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null && pwd )"

# Resolve cross-compile-aware AR and RANLIB. Dockcross images may set
# CROSS_TRIPLE even on native linux-amd64 where triple-prefixed binutils do not
# exist, so prefer existing env vars, then sibling tools of $AR, then
# $CROSS_TRIPLE-prefixed tools, before falling back to bare ar/ranlib.
if [[ -z "${AR:-}" ]]; then
  if [[ -n "${CROSS_TRIPLE:-}" ]] && command -v "${CROSS_TRIPLE}-ar" >/dev/null 2>&1; then
    AR="${CROSS_TRIPLE}-ar"
  else
    AR="ar"
  fi
fi
if [[ -z "${RANLIB:-}" ]]; then
  if [[ "${AR}" == *ar ]] && command -v "${AR%ar}ranlib" >/dev/null 2>&1; then
    RANLIB="${AR%ar}ranlib"
  elif [[ -n "${CROSS_TRIPLE:-}" ]] && command -v "${CROSS_TRIPLE}-ranlib" >/dev/null 2>&1; then
    RANLIB="${CROSS_TRIPLE}-ranlib"
  else
    RANLIB="ranlib"
  fi
fi
export AR RANLIB

# The bison 3.7 prebuilt has a broken $PATH lookup for m4 (b/42079974), and
# flex also honors $M4; wire M4 and BISON_PKGDATADIR explicitly.
export M4="$(command -v m4)"
BISON_SHARE_DIR="$(cd "$(dirname "$(command -v bison)")/.." && pwd)/share/bison"
if [[ -d "${BISON_SHARE_DIR}" ]]; then
  export BISON_PKGDATADIR="${BISON_SHARE_DIR}"
fi

NPROC="$(nproc)"

# Override upstream CFLAGS without -Werror so builds do not break on older
# dockcross GCC versions (e.g. GCC 8.5 in linux-arm64-lts) and stay optimized
# even if the container exports an empty CFLAGS.
BASE_CFLAGS="${CFLAGS:+${CFLAGS} }-O2 -Wall"

# 1. Build static libsepol.a (including CIL support used by <sepol/module_to_cil.h>).
make -C libsepol/src -j"${NPROC}" \
  CC="${CC:-cc}" \
  AR="${AR}" \
  RANLIB="${RANLIB}" \
  CFLAGS="${BASE_CFLAGS}" \
  libsepol.a

# 2. Build standalone checkpolicy linked against libsepol.a.
# checkpolicy/Makefile uses $(CPPFLAGS) for header search paths.
make -C checkpolicy -j"${NPROC}" \
  CC="${CC:-cc}" \
  CPPFLAGS="${CPPFLAGS:+${CPPFLAGS} }-I$(pwd)/libsepol/include" \
  CFLAGS="${BASE_CFLAGS} -fno-strict-aliasing" \
  LIBSEPOLA="$(pwd)/libsepol/src/libsepol.a" \
  checkpolicy

mkdir -p "${PREFIX}/bin"
cp checkpolicy/checkpolicy "${PREFIX}/bin/checkpolicy"

# Bundle both GPL-2.0 (checkpolicy) and LGPL-2.1 (statically linked libsepol).
# SELinux 3.12+ uses checkpolicy/LICENSE; older releases used checkpolicy/COPYING.
CHECKPOLICY_LICENSE=""
for candidate in checkpolicy/LICENSE checkpolicy/COPYING; do
  if [[ -f "${candidate}" ]]; then
    CHECKPOLICY_LICENSE="${candidate}"
    break
  fi
done
if [[ -z "${CHECKPOLICY_LICENSE}" || ! -f "libsepol/LICENSE" ]]; then
  echo "Missing expected upstream license file(s)" >&2
  exit 1
fi

{
  echo "=== checkpolicy (${CHECKPOLICY_LICENSE}) ==="
  cat "${CHECKPOLICY_LICENSE}"
  echo ""
  echo "=== libsepol (libsepol/LICENSE) ==="
  cat libsepol/LICENSE
} > "${PREFIX}/LICENSE"

sed -e "s|@VERSION@|${_3PP_VERSION}|g" \
  "${SCRIPT_DIR}/README.fuchsia.template" > "${PREFIX}/README.fuchsia"
