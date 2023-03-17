create {
    platform_re: "linux-amd64|mac-(amd64|arm64)"
    source {
        script { name: "fetch.sh" }
        unpack_archive: true
    }
    build{
      tool: "bazel"
    }
}
