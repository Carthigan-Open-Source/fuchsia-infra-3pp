#!/usr/bin/env bash
# Copyright 2024 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

set -eux -o pipefail

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null && pwd )"

PREFIX="$1"
DEPS="$2"

# `go build -o` uses the output name verbatim, so add the extension Windows
# needs to recognize the binary as executable.
EXE=""
if [[ "${_3PP_PLATFORM}" == windows-* ]]; then
  EXE=".exe"
fi

"$DEPS/bin/go" mod tidy
"$DEPS/bin/go" build -o "${PREFIX}/bazelisk${EXE}" .

# Install the same binary as both `bazel` and `bazelisk`.
cp "${PREFIX}/bazelisk${EXE}" "${PREFIX}/bazel${EXE}"
cp LICENSE "${PREFIX}/LICENSE"

# Generate README.fuchsia while injecting the right version.
sed -e 's|@VERSION@|'"${_3PP_VERSION}"'|g' \
    "${SCRIPT_DIR}"/README.fuchsia.template > "${PREFIX}/README.fuchsia"
