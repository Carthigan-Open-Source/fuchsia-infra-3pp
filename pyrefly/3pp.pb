create {
  platform_re: "linux-amd64|linux-arm64"
  source {
    git {
      repo: "https://fuchsia.googlesource.com/third_party/github.com/facebook/pyrefly"
      # Upstream release tags are bare versions (e.g. "1.3.2"). Pin to an
      # exact stable release so that pre-release tags such as "1.4.0-dev.3"
      # are never picked up automatically. Bump this value to roll pyrefly.
      # TODO(https://fxbug.dev/574531153): Unpin (together with the Rust
      # toolchain below) once `allocative` builds on newer Rust nightlies.
      tag_pattern: "%s"
      version_restriction {
        op: EQ
        val: "1.3.2"
      }
    }
    # Bump the patch version whenever the build changes so 3pp rebuilds an
    # already-uploaded version with a distinguishable tag. History:
    # "1": first compiled build (earlier uploads were the raw source tree).
    # "2": jemalloc built for 64K pages on linux-arm64.
    # "3": add mac-arm64 and windows-amd64 builds.
    patch_version: "3"
  }

  build {
    # Rust toolchain constraints for pyrefly 1.3.2:
    # - Its dependencies (ruff_*, uv-*) require rustc >= 1.96.
    # - The `allocative` crate enables extra impls on any "nightly" rustc,
    #   which fail to compile (E0119) on nightlies from ~2026-08 onward.
    # The 2026-07-30 Fuchsia toolchain (rustc 1.99.0-nightly) satisfies both.
    #
    # Clang was pinned to the version used by fuchsia.git (manifests/jiri.lock)
    # at the time.
    external_tool: "fuchsia/third_party/clang/${platform}@git_revision:3493720eca95cf844a8d7e58fdd12e0e5644e7d0"
    external_tool: "fuchsia/third_party/rust/host/${platform}@git_revisions:8ab9fdff5a91b9f2b5ed57fb0275452d9a0d0280,5b897d9b57494ef37615cd9af88507a212ab5703"
    external_tool: "fuchsia/third_party/rust/target/x86_64-unknown-linux-gnu@git_revisions:8ab9fdff5a91b9f2b5ed57fb0275452d9a0d0280,5b897d9b57494ef37615cd9af88507a212ab5703"
    external_tool: "fuchsia/third_party/rust/target/aarch64-unknown-linux-gnu@git_revisions:8ab9fdff5a91b9f2b5ed57fb0275452d9a0d0280,5b897d9b57494ef37615cd9af88507a212ab5703"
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
    version_file: ".versions/pyrefly.version"
  }
}

create {
  platform_re: "mac-arm64"
  source {
    git {
      repo: "https://fuchsia.googlesource.com/third_party/github.com/facebook/pyrefly"
      tag_pattern: "%s"
      version_restriction {
        op: EQ
        val: "1.3.2"
      }
    }
    patch_version: "3"
  }

  build {
    external_tool: "fuchsia/third_party/clang/${platform}@git_revision:3493720eca95cf844a8d7e58fdd12e0e5644e7d0"
    external_tool: "fuchsia/third_party/rust/host/${platform}@git_revisions:8ab9fdff5a91b9f2b5ed57fb0275452d9a0d0280,5b897d9b57494ef37615cd9af88507a212ab5703"
    external_tool: "fuchsia/third_party/rust/target/aarch64-apple-darwin@git_revisions:8ab9fdff5a91b9f2b5ed57fb0275452d9a0d0280,5b897d9b57494ef37615cd9af88507a212ab5703"
    external_tool: "fuchsia/third_party/make/${platform}@version:4.3"
    install: ["install.sh"]
  }

  package {
    version_file: ".versions/pyrefly.version"
  }
}

create {
  platform_re: "windows-amd64"
  source {
    git {
      repo: "https://fuchsia.googlesource.com/third_party/github.com/facebook/pyrefly"
      tag_pattern: "%s"
      version_restriction {
        op: EQ
        val: "1.3.2"
      }
    }
    patch_version: "3"
  }

  build {
    external_tool: "fuchsia/third_party/clang/${platform}@git_revision:3493720eca95cf844a8d7e58fdd12e0e5644e7d0"
    external_tool: "fuchsia/third_party/rust/host/${platform}@git_revisions:8ab9fdff5a91b9f2b5ed57fb0275452d9a0d0280,5b897d9b57494ef37615cd9af88507a212ab5703"
    external_tool: "fuchsia/third_party/rust/target/x86_64-pc-windows-msvc@git_revisions:8ab9fdff5a91b9f2b5ed57fb0275452d9a0d0280,5b897d9b57494ef37615cd9af88507a212ab5703"
    install: ["install.sh"]
  }

  package {
    version_file: ".versions/pyrefly.version"
  }
}
