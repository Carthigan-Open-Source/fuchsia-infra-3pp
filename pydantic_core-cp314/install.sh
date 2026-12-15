#!/bin/bash
# Copyright 2026 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PREFIX="$1"
_3PP_VERSION="${_3PP_VERSION:-unknown}"

wheels=(pydantic_core-*.whl)
if [[ ${#wheels[@]} -ne 1 || ! -f "${wheels[0]}" ]]; then
  echo >&2 "Expected exactly one pydantic_core-*.whl, found: ${wheels[*]}"
  exit 1
fi
WHEEL="${wheels[0]}"

cp "${WHEEL}" "${PREFIX}/${WHEEL}"

MEMBERS="$(unzip -Z1 "${WHEEL}")"
LICENSE_MEMBER="$(grep -m1 -E '\.dist-info/(licenses/)?LICENSE$' <<< "${MEMBERS}" || true)"
if [[ -z "${LICENSE_MEMBER}" ]]; then
  echo >&2 "Missing LICENSE inside ${WHEEL}"
  exit 1
fi
unzip -p "${WHEEL}" "${LICENSE_MEMBER}" > "${PREFIX}/LICENSE"

sed -e "s|@VERSION@|${_3PP_VERSION}|g" \
  "${SCRIPT_DIR}/README.fuchsia.template" > "${PREFIX}/README.fuchsia"
