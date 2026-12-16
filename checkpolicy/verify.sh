#!/usr/bin/env bash
# Copyright 2026 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

set -euxo pipefail

# First and only positional argument is the path to the built cipd package file.
pkg="$1"

tempdir="$(mktemp -d)"
trap 'rm -rf "${tempdir}"' EXIT

cipd pkg-deploy "${pkg}" -root "${tempdir}"

test -x "${tempdir}/bin/checkpolicy"
test -s "${tempdir}/LICENSE"
test -s "${tempdir}/README.fuchsia"
grep -Fq "Version: ${_3PP_VERSION}" "${tempdir}/README.fuchsia"

# Verify the packaged binary is an ELF executable for the target architecture
# (ELF e_machine at byte offset 18, little-endian: 62 = x86-64, 183 = AArch64).
elf_machine="$(od -An -tu2 -j18 -N2 "${tempdir}/bin/checkpolicy" | tr -d '[:space:]')"
case "${_3PP_PLATFORM}" in
  linux-amd64) expected_machine="62" ;;
  linux-arm64) expected_machine="183" ;;
  *)
    echo "Unsupported platform: ${_3PP_PLATFORM}" >&2
    exit 1
    ;;
esac
if [[ "${elf_machine}" != "${expected_machine}" ]]; then
  echo "Unexpected ELF e_machine '${elf_machine}' for ${_3PP_PLATFORM} (expected '${expected_machine}')" >&2
  exit 1
fi

if [[ "${_3PP_PLATFORM}" != "${_3PP_TOOL_PLATFORM}" ]]; then
  echo "Skipping binary execution test for cross-compiled ${pkg} (${_3PP_PLATFORM} on ${_3PP_TOOL_PLATFORM})."
  exit 0
fi

"${tempdir}/bin/checkpolicy" -V
