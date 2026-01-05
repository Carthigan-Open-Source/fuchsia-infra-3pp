#!/usr/bin/env bash
# Copyright 2025 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

set -eu -o pipefail

# First and only positional argument is the path to the built cipd package file.
pkg="$1"

tempdir="$(mktemp -d)"
trap "rm -rf $tempdir" EXIT

cipd pkg-deploy "$pkg" -root "$tempdir"

ls -lahR $tempdir

if [[ ! -f "$tempdir/bin/xtables-legacy-multi" ]]; then
    echo "xtables-legacy-multi missing from package!"
    exit 1
fi

exit 0
