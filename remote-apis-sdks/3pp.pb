create {
    platform_re: "TODO: b/394348513 - Re-enable when functional again."
    # platform_re: "linux-amd64|mac-amd64"
    source {
        script { name: "fetch.sh" }
        unpack_archive: true
    }
    build{
      external_tool: "fuchsia/third_party/bazel/${platform}@2@5.3.2.2"
    }
}
