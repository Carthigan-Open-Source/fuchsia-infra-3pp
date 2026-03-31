#!/bin/bash
# Copyright 2022 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

set -e
set -x
set -o pipefail

PREFIX="$1"
DEPS="$2"

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null && pwd )"

export PATH="$DEPS/bin:$PATH"

"$DEPS/bin/cmake" -S ./ -B ./out -G Ninja \
      -DCMAKE_INSTALL_PREFIX=$PREFIX

"$DEPS/bin/cmake" --build out
"$DEPS/bin/cmake" --build out -t install

