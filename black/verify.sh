#!/usr/bin/env bash
# Copyright 2022 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

set -eu -o pipefail

# First and only positional argument is the path to the built cipd package file.
pkg="$1"

tempdir="$(mktemp -d)"
trap "rm -rf $tempdir" EXIT

cipd pkg-deploy "$pkg" -root "$tempdir"

# In the 3pp verification environment, the external_tool cpython3 is unpacked in
# ../tools_prefix/bin relative to the verify working directory.
if [[ -d "../tools_prefix/bin" ]]; then
  export PATH="$(cd ../tools_prefix/bin && pwd):$PATH"
fi

black="$tempdir/black"

unformatted="
def func[T](  bar: T, baz: T) -> T :
  print(
'I am not formatted correctly :(')
  return bar
"
echo "$unformatted" > "$tempdir/unformatted.py"

formatted='def func[T](bar: T, baz: T) -> T:
    print("I am formatted correctly!")
    return bar'
echo "$formatted" > "$tempdir/formatted.py"

if ! "$black" --check --diff "$tempdir/formatted.py"; then
  echo "Expected black --check to pass on a formatted file"
  exit 1
fi

if "$black" --check "$tempdir/unformatted.py"; then
  echo "Expected black --check to fail on a badly formatted file"
  exit 1
fi

"$black" "$tempdir/unformatted.py"
if ! "$black" --check --diff "$tempdir/unformatted.py"; then
  echo "Expected black to format unformatted.py in place (including --safe AST check)"
  exit 1
fi

echo
echo "All checks passed!"
