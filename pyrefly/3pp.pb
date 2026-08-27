create {
  platform_re: "(linux|mac)-(amd64|arm64)"
  source {
    git {
      repo: "https://fuchsia.googlesource.com/third_party/github.com/facebook/pyrefly"
    }
  }
  package {
    version_file: ".versions/pyrefly.version"
  }
}
