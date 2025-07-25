#!/bin/bash
# Copyright 2025 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

set -ex

PKG_DIR="$1"
DEPS_PREFIX="$2"

# The JDK specified in `3pp.pb` as an `external_tool` is unpacked into the
# DEPS_PREFIX directory. We need to find it and set JAVA_HOME.
# We search for the `java` binary and then derive its root directory.
# `head -n 1` ensures we only get one path if multiple are found.
JAVA_BIN=$(find -L "${DEPS_PREFIX}" -type f -name java | head -n 1)
export JAVA_HOME=$(dirname "$(dirname "${JAVA_BIN}")")

chmod +x ./gradlew
./gradlew assemble -PskipAndroid=true -PskipCodegen=true

mkdir -p "${PKG_DIR}/jars"
find . -name "*.jar" -path "*/build/libs/*" -exec cp {} "${PKG_DIR}/jars" \;
cp LICENSE "${PKG_DIR}"
