#!/bin/bash
# Copyright 2022 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

set -euxo pipefail
make

# clean up everything except for fsatrace and fsatrace.so
mkdir tmp/
mv * tmp/
mv tmp/fsatrace .
mv tmp/fsatrace.so .
rm -rf tmp/