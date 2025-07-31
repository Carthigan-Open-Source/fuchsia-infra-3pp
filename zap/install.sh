#!/bin/bash
# Copyright 2022 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

set -e
set -x
set -o pipefail

PREFIX="$1"
DEPS="$2"

# Add a platform-specific build script to package.json.
node -e '
const fs = require("fs");
const pkgJsonPath = "package.json";
const pkg = JSON.parse(fs.readFileSync(pkgJsonPath, "utf-8"));
pkg.scripts["dist"] = "electron-builder --dir";
pkg.scripts["postinstall"] = "electron-builder install-app-deps";
fs.writeFileSync(pkgJsonPath, JSON.stringify(pkg, null, 2) + "\n");
'

node --version
npm --version

npm install
npm run build
npm run dist

# Find the output directory. It's named differently on different platforms.
OUTPUT_DIR=$(find dist -maxdepth 2 -type d \( -name "mac" -o -name "mac-arm64" -o -name "linux-unpacked" -o -name "win-unpacked" \))

if [ -z "$OUTPUT_DIR" ]; then
  echo "Error: Could not find the output directory in dist/."
  exit 1
fi

mkdir -p "$PREFIX/"
cp -r "${OUTPUT_DIR}/." "${PREFIX}/"

if [[ "$(uname)" == "Darwin" ]]; then
  # The afterPack hook is not triggered on mac with --dir, so we manually
  # copy the extra files that are part of the final package.
  cp "apack.json" "${PREFIX}/"
  cp "src/assets/zap.png" "${PREFIX}/"
fi

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null && pwd )"
cp "LICENSE.txt" "${PREFIX}/LICENSE"
sed -e 's|@VERSION@|'"${_3PP_VERSION}"'|g' \
    "${SCRIPT_DIR}"/README.fuchsia.template > "${PREFIX}/README.fuchsia"
