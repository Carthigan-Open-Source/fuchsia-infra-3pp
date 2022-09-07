create {
  platform_re: "linux-amd64"
  source {
    git {
      repo: "https://github.com/ccache/ccache"
      tag_pattern: "v%s"
    }
  }

  build {
    external_dep: "infra/3pp/static_libs/libzstd/${platform}@2@1.5.2"
    external_dep: "infra/3pp/tools/cmake/${platform}@2@3.23.2"
  }

  package {
    version_file: ".versions/ccache.version"
  }
}

upload {}
