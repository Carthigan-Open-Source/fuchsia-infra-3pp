create {
  platform_re: "(linux|mac)-(amd64|arm64)|windows-amd64"
  source {
    git {
      # Uses Pigweed's Git-on-Borg mirror of github.com/probe-rs/probe-rs.
      # Can be switched to fuchsia.googlesource.com/third_party/github.com/probe-rs/probe-rs
      # if mirrored under the Fuchsia Gerrit host.
      repo: "https://pigweed.googlesource.com/third_party/github/probe-rs/probe-rs"
      tag_pattern: "v%s"
    }
  }

  build {
    install: ["install.sh"]
  }

  package {
    version_file: ".versions/probe-rs.version"
  }
}

create {
  platform_re: "linux-(amd64|arm64)"
  build {
    # Note: support_3pp merges `create` blocks via `dict.update` on each
    # sub-message (`resolved_create['build'].update(...)`), which replaces
    # repeated fields like `external_tool` rather than appending, so `rust/host`
    # must be listed in each platform's `external_tool` list.
    external_tool: "fuchsia/third_party/clang/${platform}@git_revision:3493720eca95cf844a8d7e58fdd12e0e5644e7d0"
    external_tool: "fuchsia/third_party/rust/host/${platform}@git_revisions:c26ce708de5d14682647895d2f3caf38f70b5aa6,3493720eca95cf844a8d7e58fdd12e0e5644e7d0"
    external_tool: "fuchsia/third_party/rust/target/x86_64-unknown-linux-gnu@git_revisions:c26ce708de5d14682647895d2f3caf38f70b5aa6,3493720eca95cf844a8d7e58fdd12e0e5644e7d0"
    external_tool: "fuchsia/third_party/rust/target/aarch64-unknown-linux-gnu@git_revisions:c26ce708de5d14682647895d2f3caf38f70b5aa6,3493720eca95cf844a8d7e58fdd12e0e5644e7d0"
    # Linux sysroot (glibc 2.18, amd64 + arm64) used as the link target so
    # the binary runs on older Linux hosts.
    external_dep: "fuchsia/third_party/sysroot/linux@git_revision:1d35e3be9be587ed0de81ea4208be7cc01a7748c"

    # Rust host toolchain requires glibc >= 2.18 to run. The docker image
    # version used by 3pp is too old (CentOS 7, with glibc 2.17) in order
    # to comply with PEP 599.
    no_docker_env: true
  }
}

create {
  platform_re: "mac-(amd64|arm64)"
  build {
    external_tool: "fuchsia/third_party/rust/host/${platform}@git_revisions:c26ce708de5d14682647895d2f3caf38f70b5aa6,3493720eca95cf844a8d7e58fdd12e0e5644e7d0"
    external_tool: "fuchsia/third_party/rust/target/x86_64-apple-darwin@git_revisions:c26ce708de5d14682647895d2f3caf38f70b5aa6,3493720eca95cf844a8d7e58fdd12e0e5644e7d0"
    external_tool: "fuchsia/third_party/rust/target/aarch64-apple-darwin@git_revisions:c26ce708de5d14682647895d2f3caf38f70b5aa6,3493720eca95cf844a8d7e58fdd12e0e5644e7d0"
  }
  verify {
    test: ["verify.sh"]
  }
}

create {
  platform_re: "windows-amd64"
  build {
    external_tool: "fuchsia/third_party/clang/${platform}@git_revision:3493720eca95cf844a8d7e58fdd12e0e5644e7d0"
    external_tool: "fuchsia/third_party/rust/host/${platform}@git_revisions:c26ce708de5d14682647895d2f3caf38f70b5aa6,3493720eca95cf844a8d7e58fdd12e0e5644e7d0"
    external_tool: "fuchsia/third_party/rust/target/x86_64-pc-windows-msvc@git_revisions:c26ce708de5d14682647895d2f3caf38f70b5aa6,3493720eca95cf844a8d7e58fdd12e0e5644e7d0"
  }
  verify {
    test: ["verify.sh"]
  }
}

upload {}
