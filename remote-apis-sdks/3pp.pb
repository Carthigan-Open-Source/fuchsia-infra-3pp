create {
    platform_re: "linux-amd64|mac-amd64"
    source {
        script { name: "fetch.sh" }
        unpack_archive: true
    }
    build{
      tool: "bazel@2@5.3.2.2"
    }
}
