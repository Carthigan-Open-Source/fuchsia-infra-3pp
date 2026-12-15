# Copyright 2026 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

create {
  platform_re: "linux-(amd64|arm64)|mac-(amd64|arm64)"
  source {
    script { name: "fetch.py" }
    unpack_archive: false
  }
  build {
    install: ["install.sh"]
    no_docker_env: true
    no_toolchain: true
  }
  package {
    version_file: ".versions/pydantic_core-cp314.version"
  }
  verify {
    test: ["verify.sh"]
  }
}

upload {
  pkg_prefix: "python/wheels"
}
