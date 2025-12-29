#!/bin/bash
# Copyright 2025 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

set -euxo pipefail

PREFIX="$1"

./autogen.sh
./configure --disable-shared --disable-nftables --prefix=$PREFIX

make -j $(nproc)

# `make install` would install the binary with symlinks to the same binary.
# It also copies the man pages. We need only the binary, so it's copied
# directly.
strip iptables/xtables-legacy-multi
mkdir -p $PREFIX/bin
cp iptables/xtables-legacy-multi $PREFIX/bin/
