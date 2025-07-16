#!/usr/bin/env bash
# Copyright 2024 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

set -e
set -x
set -o pipefail

PREFIX="$1"
VENV_DIR="${PREFIX}/venv"

echo "--- Verifying Python Version ---"
which python3
python3 --version
echo "--------------------------------"

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null && pwd )"

# Create a virtual environment directly in the destination.
python3 -m venv "${VENV_DIR}"

# Install black and its dependencies into the venv.
# The `.` installs the black package from the current source directory.
"${VENV_DIR}/bin/python" -m pip install --upgrade pip
"${VENV_DIR}/bin/python" -m pip install .[colorama]

# Create a wrapper script to execute black from the venv.
# We explicitly call the venv's python to run the black script. This
# avoids issues with the shebang in the black script, which may not be
# relocatable.
cat > "${PREFIX}/black" <<EOF
#!/bin/sh
# Copyright 2024 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.
SCRIPT_DIR="\$(cd "\$(dirname "\$0")" && pwd)"
exec "\${SCRIPT_DIR}/venv/bin/python" "\${SCRIPT_DIR}/venv/bin/black" "\$@"
EOF

chmod a+x "${PREFIX}/black"

# Copy over license file.
cp LICENSE "${PREFIX}/LICENSE"

# Generate README.fuchsia while injecting the right version.
sed -e 's|@VERSION@|'"${_3PP_VERSION}"'|g' \
    "${SCRIPT_DIR}"/README.fuchsia.template > "${PREFIX}/README.fuchsia"

# Copy over OWNERS file.
cp "${SCRIPT_DIR}/OWNERS" "${PREFIX}/OWNERS"

