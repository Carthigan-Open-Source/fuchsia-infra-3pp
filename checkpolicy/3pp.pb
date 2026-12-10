# Copyright 2026 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

create {
  platform_re: "linux-(amd64|arm64)"
  source {
    git {
      repo: "https://fuchsia.googlesource.com/third_party/github.com/SELinuxProject/selinux"
      tag_pattern: "checkpolicy-%s"
      tag_filter_re: "^checkpolicy-[0-9]+\\.[0-9]+(\\.[0-9]+)?$"
    }
  }
  build {
    external_tool: "fuchsia/third_party/flex/${platform}@2.6.4"
    external_tool: "fuchsia/third_party/bison/${platform}@3.7"
    external_tool: "fuchsia/third_party/m4/${platform}@1.4.18"
    install: ["install.sh"]
  }
  package {
    version_file: ".versions/checkpolicy.version"
  }
  verify {
    test: ["verify.sh"]
  }
}

upload {}
