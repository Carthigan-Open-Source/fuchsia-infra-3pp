create {
    platform_re: "linux-amd64|mac-amd64"
    source {
        git {
            repo: "https://fuchsia.googlesource.com/third_party/github.com/jacereda/fsatrace"
            tag_pattern: "v%s"
        }
    }
}

upload {
    pkg_name_override: "fuchsia/fsatrace"
}