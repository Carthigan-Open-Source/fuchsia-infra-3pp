create {
  platform_re: "linux-amd64|mac-arm64"
  source {
    git {
      repo: "https://fuchsia.googlesource.com/third_party/bloaty"
      fixed_commit: "4a601b636e2347322d0371c8bf8ca5eaeaca4bac"
    }
  }
  build {
    install: "install.sh"
    external_dep: "fuchsia/third_party/cmake/${platform}@git_revision:811768e742db0de0136914b0e95b022447d48edb"
    external_dep: "fuchsia/third_party/ninja/${platform}@git_revision:2ffe6b78c670918ee6ec35b8205e309acdc8542b"
  }

  package {
    version_file: ".versions/bloaty.version"
  }
}
