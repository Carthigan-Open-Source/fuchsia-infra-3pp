create {
  # Linux only for now: the Fuchsia build runs on Linux hosts, and Rust
  # builds on the Mac/Windows 3pp builders need extra toolchain setup.
  platform_re: "linux-amd64|linux-arm64"
  source {
    git {
      repo: "https://fuchsia.googlesource.com/third_party/github.com/astral-sh/ruff"
      # Upstream release tags are bare versions (e.g. "0.17.1") and ruff does
      # not publish pre-release tags, so track the latest release.
      tag_pattern: "%s"
    }
    # Earlier uploads of this package contained the raw source tree instead
    # of a compiled binary (with patch version "1"). Bumping the patch version
    # makes 3pp rebuild versions that already exist, with distinguishable tags.
    patch_version: "2"
  }

  build {
    # Ruff requires rustc >= 1.97 (rust-version in its Cargo.toml). Both
    # toolchains were pinned to the versions used by fuchsia.git
    # (manifests/jiri.lock) at the time.
    external_tool: "fuchsia/third_party/clang/${platform}@git_revision:3493720eca95cf844a8d7e58fdd12e0e5644e7d0"
    external_tool: "fuchsia/third_party/rust/host/${platform}@git_revisions:c26ce708de5d14682647895d2f3caf38f70b5aa6,3493720eca95cf844a8d7e58fdd12e0e5644e7d0"
    external_tool: "fuchsia/third_party/rust/target/x86_64-unknown-linux-gnu@git_revisions:c26ce708de5d14682647895d2f3caf38f70b5aa6,3493720eca95cf844a8d7e58fdd12e0e5644e7d0"
    external_tool: "fuchsia/third_party/rust/target/aarch64-unknown-linux-gnu@git_revisions:c26ce708de5d14682647895d2f3caf38f70b5aa6,3493720eca95cf844a8d7e58fdd12e0e5644e7d0"
    # GNU make is needed by the tikv-jemalloc-sys build script (it runs
    # jemalloc's configure + make); the 3pp bots do not provide it.
    external_tool: "fuchsia/third_party/make/${platform}@version:4.3"
    # Linux sysroot (glibc 2.18, amd64 + arm64) used as the link target so
    # the binary runs on older Linux hosts. Pinned to the fuchsia.git version.
    external_dep: "fuchsia/third_party/sysroot/linux@git_revision:1d35e3be9be587ed0de81ea4208be7cc01a7748c"
    install: ["install.sh"]

    # Rust host toolchain requires glibc >= 2.18 to run. The docker image
    # version used by 3pp is too old (CentOS 7, with glibc 2.17) in order
    # to comply with PEP 599.
    no_docker_env: true
  }

  package {
    version_file: ".versions/ruff.version"
  }
}
