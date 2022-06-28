#!/bin/bash
# Copyright 2022 The Chromium Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.
set -e
set -x
set -o pipefail
PREFIX="$1"
DEPS_PREFIX="$2"
mkdir build
cd build
$DEPS_PREFIX/bin/cmake \
  -DCMAKE_BUILD_TYPE=Release \
  -DZSTD_LIBRARY="$DEPS_PREFIX/lib/libzstd.a" \
  -DZSTD_INCLUDE_DIR="$DEPS_PREFIX/include" \
  -DREDIS_STORAGE_BACKEND=OFF \
  -DCMAKE_INSTALL_PREFIX="$PREFIX" \
  ..
make -j$(nproc)
make install
