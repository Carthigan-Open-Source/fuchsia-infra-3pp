#!/usr/bin/env bash
# Copyright 2026 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

set -euxo pipefail

if [[ "${_3PP_PLATFORM}" != "${_3PP_TOOL_PLATFORM}" ]]; then
  echo "Cannot run tests on cross-compiled binary (${_3PP_PLATFORM} on ${_3PP_TOOL_PLATFORM})."
  exit 0
fi

pkg="$1"
mkdir -p unpacked
unzip -q "${pkg}" -d unpacked

EXE=""
if [[ "${_3PP_PLATFORM}" == windows-* ]]; then
  EXE=".exe"
fi

probe_rs="unpacked/bin/probe-rs${EXE}"
chmod +x "${probe_rs}"

version_out="$("./${probe_rs}" --version | tr -d '\r')"
echo "${version_out}"

expected_version="${_3PP_VERSION#v}"
if [[ "${version_out}" != "probe-rs ${expected_version}"* ]]; then
  echo "Unexpected probe-rs version: '${version_out}' (expected 'probe-rs ${expected_version}...')" >&2
  exit 1
fi

"./${probe_rs}" chip info RP2350 >/dev/null
