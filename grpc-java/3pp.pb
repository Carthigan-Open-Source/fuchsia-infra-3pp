# This file uses multiple 'create' blocks. The 3pp recipe system merges the
# blocks that have a matching 'platform_re' for the current build platform.

# Common create block for shared settings across all platforms.
create {
  platform_re: "(linux|mac)-(amd64|arm64)"

  source {
    git {
      repo: "https://fuchsia.googlesource.com/third_party/github.com/grpc/grpc-java"
      tag_pattern: "v%s"
    }
    patch_version: "1"
  }

  # The default install script is "install.sh", so this is implicitly used.
  build {
    external_dep: "infra/3pp/tools/protoc/${platform}@3@31.1"
  }
}

# Create block for Linux on Intel (amd64) specific dependencies.
create {
  platform_re: "linux-amd64"
  build {
    external_dep: "chromium/third_party/jdk/linux-amd64@2@jdk-23.0.2+7.2a53f2bf67.cr0"
  }
}

# Create block for Linux on ARM (arm64) specific dependencies.
# This uses the linux-amd64 JDK as a fallback.
create {
  platform_re: "linux-arm64"
  build {
    external_dep: "chromium/third_party/jdk/linux-amd64@2@jdk-23.0.2+7.2a53f2bf67.cr0"
  }
}

# Create block for macOS on Apple Silicon (arm64) specific dependencies.
create {
  platform_re: "mac-arm64"
  build {
    external_dep: "chromium/third_party/jdk/mac-arm64@2@jdk-23.0.2+7.2a53f2bf67.cr0"
  }
}

# Create block for macOS on Intel (amd64) specific dependencies.
create {
  platform_re: "mac-amd64"
  build {
    external_dep: "flutter/java/openjdk/mac-amd64@21"
  }
}


upload {
  # By default, this packages the entire output directory ($PKG_DIR)
  # into the final CIPD package.
}


