#!/bin/bash
# Copyright 2026 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

set -euo pipefail

unzip -q "$1"

for f in LICENSE README.fuchsia; do
  if [[ ! -s "${f}" ]]; then
    echo >&2 "Missing or empty file: ${f}"
    exit 1
  fi
done

wheels=(protobuf-*.whl)
if [[ ${#wheels[@]} -ne 1 || ! -f "${wheels[0]}" ]]; then
  echo >&2 "Expected exactly one protobuf-*.whl, found: ${wheels[*]}"
  exit 1
fi

MEMBERS="$(unzip -Z1 "${wheels[0]}")"
if ! grep -qx 'google/protobuf/__init__.py' <<< "${MEMBERS}"; then
  echo >&2 "Missing google/protobuf/__init__.py inside ${wheels[0]}"
  exit 1
fi
