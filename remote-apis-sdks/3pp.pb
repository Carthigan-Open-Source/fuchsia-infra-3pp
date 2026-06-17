create {
    platform_re: "linux-amd64|mac-amd64|mac-arm64"
    source {
        script { name: "fetch.sh" }
        unpack_archive: true
    }
    build{
      # remote-apis-sdks is a pure Go project.
      # Switched from Bazel to Go toolchain because:
      # 1. Bazel 8.0.x has a Bzlmod bug parsing grpc@1.76.0.bcr.1.
      # 2. Bazel 8.5+ and 9.x binaries in CIPD require GLIBC >= 2.25,
      #    which is incompatible with the 3pp manylinux container (GLIBC 2.17).
      external_dep: "infra/3pp/tools/go/${platform}@3@1.26.4"
    }
}
