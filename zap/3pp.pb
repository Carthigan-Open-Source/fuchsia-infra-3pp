create {
  platform_re: "linux-arm64|linux-amd64|mac-amd64|mac-arm64|windows-amd64"
  source {
    git {
      repo: "https://fuchsia.googlesource.com/third_party/github.com/project-chip/zap"
      tag_pattern: "v%s"
    }
    patch_version: "1"
  }
  build {
    external_tool: "infra/3pp/tools/nodejs/${platform}@2@16.13.0"
  }

  package {
    version_file: ".versions/zap.version"
  }
}

upload {}
