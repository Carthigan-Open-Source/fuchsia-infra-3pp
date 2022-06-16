create {
  platform_re: "linux-.*|mac-.*"
  source {
    git {
      repo: "https://fuchsia.googlesource.com/third_party/zstd"
      tag_pattern: "v%s"
    }
  }
  build {
  }
}

upload { pkg_prefix: "static_libs" }

