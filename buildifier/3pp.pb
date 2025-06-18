create {
  platform_re: "linux-amd64|mac-(amd64|arm64)"
  source {
    git {
      repo: "https://fuchsia.googlesource.com/third_party/github.com/bazelbuild/buildtools"
      tag_pattern: "v%s"
    }
    cpe_base_address: "cpe:/a:google:buildifier"
    patch_version: "1"
  }

  build {
    external_dep: "infra/3pp/tools/go/${platform}@2@1.21.1"
  }

  package {
    version_file: ".versions/buildifier.version"
  }

  verify {
    test: [ "verify.sh" ]
  }
}
