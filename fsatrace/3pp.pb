create {
    platform_re: "linux-amd64|mac-amd64"
    source {
        git {
            repo: "https://fuchsia.googlesource.com/third_party/github.com/jacereda/fsatrace"
            fixed_commit: "293203db83ebf37e63bd5477daf5b26dc98f8667"
        }
    }
    build {}
}
