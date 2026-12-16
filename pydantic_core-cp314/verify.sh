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

wheels=(pydantic_core-*.whl)
if [[ ${#wheels[@]} -ne 1 || ! -f "${wheels[0]}" ]]; then
  echo >&2 "Expected exactly one pydantic_core-*.whl, found: ${wheels[*]}"
  exit 1
fi
WHEEL="${wheels[0]}"

MEMBERS="$(unzip -Z1 "${WHEEL}")"
for required in pydantic_core/__init__.py pydantic_core/core_schema.py; do
  if ! grep -qx "${required}" <<< "${MEMBERS}"; then
    echo >&2 "Missing ${required} inside ${WHEEL}"
    exit 1
  fi
done

SO_COUNT="$(grep -Ec '^pydantic_core/[^/]+\.so$' <<< "${MEMBERS}")"
if [[ "${SO_COUNT}" -ne 1 ]]; then
  echo >&2 "Expected exactly one pydantic_core/*.so inside ${WHEEL}, found ${SO_COUNT}"
  exit 1
fi
