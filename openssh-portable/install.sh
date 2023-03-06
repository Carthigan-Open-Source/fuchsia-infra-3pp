#!/bin/bash
# Copyright 2023 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

set -euxo pipefail

PREFIX="$1"
DEPS="$2"

LDFLAGS="-L$DEPS/lib/ $LDFLAGS -pthread -lpthread"

autoreconf

./configure --prefix="$PREFIX" --with-ssl-dir=$DEPS

make && make install