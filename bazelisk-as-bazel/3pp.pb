create {
  platform_re: "(linux|mac)-(amd64|arm64)"
  source {
    git {
      repo: "https://fuchsia.googlesource.com/third_party/github.com/bazelbuild/bazelisk"
      tag_pattern: "v%s"
    }
    patch_version: "2"
  }

  build {
    external_dep: "infra/3pp/tools/go/${platform}@2@1.21.1"
  }

  package {
    version_file: ".versions/bazelisk-as-bazel.version"
  }
}

create {
  platform_re: "windows-amd64"
  source {
    git {
      repo: "https://fuchsia.googlesource.com/third_party/github.com/bazelbuild/bazelisk"
      tag_pattern: "v%s"
    }
    patch_version: "2"
  }

  build {
    external_dep: "infra/3pp/tools/go/${platform}@2@1.21.1"
  }

  package {
    version_file: ".versions/bazelisk-as-bazel.version"
  }
}

upload {}
