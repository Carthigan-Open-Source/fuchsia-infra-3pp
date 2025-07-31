#!/usr/bin/env bash
# Copyright 2025 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

set -eu -o pipefail

if [[ "$_3PP_PLATFORM" != "$_3PP_TOOL_PLATFORM" ]]; then
  echo "Cannot run tests on cross-compiled binary"
  exit 0
fi

# First and only positional argument is the path to the built cipd package file.
pkg="$1"

tempdir="$(mktemp -d)"
trap "rm -rf $tempdir" EXIT

cipd pkg-deploy "$pkg" -root "$tempdir"

if [[ ! -f "$tempdir/mcp-language-server" ]]; then
    echo "Failed to build mcp-language-server binary!"
    exit 1
fi

echo
echo "All checks passed!"
