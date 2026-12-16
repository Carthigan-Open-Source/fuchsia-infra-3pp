#!/usr/bin/env bash
# Copyright 2025 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

set -eux -o pipefail

PREFIX="$1"

# Delete all other platform tools except adb
find . -mindepth 1 ! -name 'adb' -exec rm -rf {} +
cp adb "${PREFIX}/"
