create {
  platform_re: "TODO: b/576628517 - Re-enable on linux-amd64"
  # platform_re: "linux-amd64"
  source {
    git {
      repo: "https://fuchsia.googlesource.com/third_party/github.com/project-chip/zap"
      # Example tags that need to be parsed in the zap repository
      #   refs/tags/v2025.07.24
      #   refs/tags/v2025.07.24-nightly
      #   refs/tags/v2025.08.27-nightly
      # We match against nightly here and upload to the same location
      tag_pattern: "v%s-nightly"
    }
    patch_version: "1"
  }
  build {
    external_tool: "infra/3pp/tools/nodejs/${platform}@2@16.13.0"
    external_tool: "infra/3pp/tools/cpython3/${platform}@3@3.11.9.chromium.36"
  }

  package {
    version_file: ".versions/zap.version"
  }
}

create {
  # TODO: b/576628517 - Re-enable on linux-arm64 and windows-amd64.
  # platform_re: "linux-arm64|mac-amd64|mac-arm64|windows-amd64"
  platform_re: "mac-amd64|mac-arm64"
  source {
    git {
      repo: "https://fuchsia.googlesource.com/third_party/github.com/project-chip/zap"
      tag_pattern: "v%s-nightly"
    }
    patch_version: "1"
  }
  build {
    external_tool: "infra/3pp/tools/nodejs/${platform}@2@18.17.0"
  }

  package {
    version_file: ".versions/zap.version"
  }
}

upload {
  # share the push with the non-nightly zap
  pkg_name_override: "zap"
}

