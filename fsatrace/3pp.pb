create {
    platform_re: "linux-amd64|mac-amd64"
    source {
        git {
            repo: "https://fuchsia.googlesource.com/third_party/github.com/jacereda/fsatrace"
            fixed_commit: "6a8a87afba5551ae1c0258808ccd139f6b270213"
        }
    }
    build {}
}
