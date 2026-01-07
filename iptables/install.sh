#!/bin/bash
# Copyright 2025 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

set -euxo pipefail

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null && pwd )"

PREFIX="$1"

# Specify autoconf include path - it doesn't find pkg.m4 otherwise.
autoreconf -fi -I /usr/share/aclocal

if [ "$_3PP_PLATFORM" == linux-arm64 ] ; then
    arch=arm
    strip=aarch64-unknown-linux-gnu-strip
else
    arch=x86_64
    strip=strip
fi

# This install is only supported on Linux -- enforced by platform_re in 3pp.pb
os=linux

./configure --host=$arch-$os --disable-shared --disable-nftables --prefix=$PREFIX

make -j $(nproc)

# `make install` would install the binary with symlinks to the same binary.
# It also copies the man pages. We need only the binary, so it's copied
# directly.
$strip iptables/xtables-legacy-multi
mkdir -p $PREFIX/bin
cp iptables/xtables-legacy-multi $PREFIX/bin/

cp COPYING "${PREFIX}"/LICENSE

# Generate README.fuchsia while injecting the right version.
sed -e 's|@VERSION@|'"${_3PP_VERSION}"'|g' \
    "${SCRIPT_DIR}"/README.fuchsia.template > "${PREFIX}/README.fuchsia"
