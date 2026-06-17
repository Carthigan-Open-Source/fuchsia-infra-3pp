#!/bin/bash
# Copyright 2023 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

set -e
set -x
set -o pipefail

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null && pwd )"

# The working directory is expected to start in the source checkout.

# This script is normally called by the 3pp LUCI recipe, but can
# be tested locally provided that:
# - The _GO_BIN env variable is set to point to a real go binary.
# - The _3PP_VERSION env variable is set to the version label.
# - The script is invoked with the path of an installation prefix.
#
# e.g.:
#    mkdir -p /tmp/install
#    rm -rf /tmp/install/*
#    _3PP_VERSION=0 ./install.sh /tmp/install

PREFIX="$1"
DEPS="${2:-}"

# Path to the source Go binary.
# This is normally passed in $2 from the 3pp recipe, but allow
# overriding it with _GO_BIN for testing this script locally.
_GO_BIN="${_GO_BIN:-go}"
if [[ -n "${DEPS}" ]]; then
  _GO_BIN="${DEPS}/bin/go"
fi

# Set _3PP_VERSION to "unknown" for local testing. This will always be set
# from the LUCI recipe.
_3PP_VERSION="${_3PP_VERSION:-unknown}"

# Build the tools:
# remote-apis-sdks is a pure Go project, so we build directly with 'go'.
# We output directly to the prefix directory.
"${_GO_BIN}" build -o "${PREFIX}/remotetool" ./go/cmd/remotetool
"${_GO_BIN}" build -o "${PREFIX}/rexec" ./go/cmd/rexec

# Copy over other necessary files.
cp LICENSE "${PREFIX}/LICENSE"

# Generate README.fuchsia while injecting the right version.
sed -e 's|@VERSION@|'"${_3PP_VERSION}"'|g' \
    "${SCRIPT_DIR}"/README.fuchsia.template > "${PREFIX}/README.fuchsia"
