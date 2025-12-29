create {
    platform_re: "linux-(amd|arm)64"
    source {
        git {
            repo: "https://fuchsia.googlesource.com/third_party/git.netfilter.org/iptables"
            tag_pattern: "v%s"
        }
    }
}
