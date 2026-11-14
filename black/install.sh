#!/usr/bin/env bash
# Copyright 2024 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

set -e
set -x
set -o pipefail

PREFIX="$1"
LIB_DIR="${PREFIX}/lib"

echo "--- Verifying Python Version ---"
which python3
python3 --version
echo "--------------------------------"

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null && pwd )"

# Install black and its runtime dependencies directly into ${PREFIX}/lib.
# The `.` installs the black package from the current source directory.
# When 3pp deploys a cached git source package from CIPD, `.git` is excluded
# and `.git_archival.txt` placeholders are unexpanded, so hatch-vcs /
# setuptools-scm requires the version via environment variables. Both are set
# because newer setuptools-scm delegates to vcs-versioning.
SETUPTOOLS_SCM_PRETEND_VERSION="${_3PP_VERSION}" \
VCS_VERSIONING_PRETEND_VERSION="${_3PP_VERSION}" \
    python3 -m pip install --target "${LIB_DIR}" --no-compile ".[colorama]"

# Remove optional compiled mypyc extensions (e.g. in pytokens, which also ships
# pure-Python modules) so that ${PREFIX}/lib is 100% pure Python and decoupled
# from a specific CPython ABI or glibc version.
find "${LIB_DIR}" -name "*.so" -delete
find "${LIB_DIR}" -name "__pycache__" -exec rm -rf {} +

cat > "${LIB_DIR}/__main__.py" <<EOF
# Copyright 2026 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.
import sys

if sys.version_info < (3, 14):
    sys.exit(
        f"error: black requires Python >= 3.14, but is running under "
        f"Python {sys.version.split()[0]} ({sys.executable})"
    )

from black import patched_main

if __name__ == "__main__":
    patched_main()
EOF

# Precompile bytecode with the pinned Python 3.14 interpreter so runtime
# invocations (which pass -B to avoid writing into the checkout) do not need to
# recompile modules on every call.
python3 -m compileall -q --invalidation-mode unchecked-hash "${LIB_DIR}"

# Create a wrapper script to execute black using Fuchsia's in-tree Python
# interpreter when available, falling back to python3 in PATH.
cat > "${PREFIX}/black" <<EOF
#!/bin/sh
# Copyright 2024 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.
SCRIPT_DIR="\$(cd "\$(dirname "\$0")" && pwd)"
VENDORED_PYTHON="\${SCRIPT_DIR}/../../python3/\$(basename "\${SCRIPT_DIR}")/bin/python3"
if [ -x "\${VENDORED_PYTHON}" ]; then
  PYTHON="\${VENDORED_PYTHON}"
elif command -v fuchsia-vendored-python >/dev/null 2>&1; then
  PYTHON="fuchsia-vendored-python"
else
  PYTHON="python3"
fi
# black/cache.py calls platformdirs.user_cache_dir("black") eagerly at import
# time before checking BLACK_CACHE_DIR, and platformdirs 4.12+ raises
# RuntimeError when HOME is unset and the UID has no /etc/passwd entry (such as
# inside shac's nsjail sandbox).
if [ -z "\${XDG_CACHE_HOME:-}" ] && [ -z "\${HOME:-}" ]; then
  export XDG_CACHE_HOME="\${BLACK_CACHE_DIR:-\${TMPDIR:-/tmp}/black-cache-\$(id -u)}"
fi
exec "\${PYTHON}" -B "\${SCRIPT_DIR}/lib" "\$@"
EOF

chmod a+x "${PREFIX}/black"

# Copy over license file.
cp LICENSE "${PREFIX}/LICENSE"

# Generate README.fuchsia while injecting the right version.
sed -e 's|@VERSION@|'"${_3PP_VERSION}"'|g' \
    "${SCRIPT_DIR}"/README.fuchsia.template > "${PREFIX}/README.fuchsia"

# Copy over OWNERS file.
cp "${SCRIPT_DIR}/OWNERS" "${PREFIX}/OWNERS"

