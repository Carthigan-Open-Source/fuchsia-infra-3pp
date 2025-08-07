create {
  platform_re: "linux-amd64"
  source {
    git {
      repo: "https://fuchsia.googlesource.com/third_party/github.com/grpc/grpc-java"
      tag_pattern: "v%s"
    }
    patch_version: "2"
  }
  build {
    external_dep: "infra/3pp/tools/cmake/${platform}@3@3.31.8.chromium.8"
    external_dep: "infra/3pp/sources/script/tools/protobuf-cpp/${platform}@2@21.12"
    external_dep: "fuchsia/third_party/autoconf/${platform}@2.69"
    external_dep: "fuchsia/third_party/automake/${platform}@1.16.2"
    external_dep: "fuchsia/third_party/m4/${platform}@1.4.18"
    external_dep: "fuchsia/third_party/libtool/${platform}@2.4.6"
    external_dep: "chromium/third_party/jdk/linux-amd64@2@jdk-23.0.2+7.2a53f2bf67.cr0"
  }
}

create {
  platform_re: "linux-arm64"
  source {
    git {
      repo: "https://fuchsia.googlesource.com/third_party/github.com/grpc/grpc-java"
      tag_pattern: "v%s"
    }
    patch_version: "2"
  }
  build {
    external_dep: "infra/3pp/tools/cmake/linux-amd64@3@3.31.8.chromium.8"
    external_dep: "chromium/third_party/mainline_clang/linux-amd64@2@clang-r487747c.cr1"
    external_dep: "infra/3pp/sources/script/tools/protobuf-cpp/${platform}@2@21.12"
    external_dep: "fuchsia/third_party/autoconf/linux-amd64@2.69"
    external_dep: "fuchsia/third_party/automake/linux-amd64@1.16.2"
    external_dep: "fuchsia/third_party/m4/linux-amd64@1.4.18"
    external_dep: "fuchsia/third_party/libtool/linux-amd64@2.4.6"
    external_dep: "chromium/third_party/jdk/linux-amd64@2@jdk-23.0.2+7.2a53f2bf67.cr0"
  }
}

create {
  platform_re: "mac-arm64"
  source {
    git {
      repo: "https://fuchsia.googlesource.com/third_party/github.com/grpc/grpc-java"
      tag_pattern: "v%s"
    }
    patch_version: "2"
  }
  build {
    external_dep: "infra/3pp/tools/cmake/${platform}@3@3.31.8.chromium.8"
    external_dep: "fuchsia/third_party/autoconf/${platform}@2.69"
    external_dep: "fuchsia/third_party/automake/${platform}@1.16.2"
    external_dep: "fuchsia/third_party/m4/${platform}@1.4.18"
    external_dep: "fuchsia/third_party/libtool/${platform}@2.4.6"
    external_dep: "infra/3pp/sources/script/tools/protobuf-cpp/${platform}@2@3.17.3"
    external_dep: "chromium/third_party/jdk/mac-arm64@2@jdk-23.0.2+7.2a53f2bf67.cr0"
  }
}

create {
  platform_re: "mac-amd64"
  source {
    git {
      repo: "https://fuchsia.googlesource.com/third_party/github.com/grpc/grpc-java"
      tag_pattern: "v%s"
    }
    patch_version: "2"
  }
  build {
    external_dep: "infra/3pp/tools/cmake/${platform}@3@3.31.8.chromium.8"
    external_dep: "fuchsia/third_party/autoconf/${platform}@2.69"
    external_dep: "fuchsia/third_party/automake/${platform}@1.16.2"
    external_dep: "fuchsia/third_party/m4/${platform}@1.4.18"
    external_dep: "fuchsia/third_party/libtool/${platform}@2.4.6"
    external_dep: "infra/3pp/sources/script/tools/protobuf-cpp/${platform}@2@3.17.3"
    external_dep: "flutter/java/openjdk/mac-amd64@21"
  }
}

upload {
  # The install.sh script will place artifacts here.
}
