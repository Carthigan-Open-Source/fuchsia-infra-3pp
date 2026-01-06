create {
    platform_re: "linux-(amd|arm)64"
    source {
        git {
            repo: "https://fuchsia.googlesource.com/third_party/git.netfilter.org/iptables"
            tag_pattern: "v%s"
        }
        patch_version: "2"
    }
    build {
        install: ["install.sh"]
        external_dep: "infra/3pp/tools/autoconf/${platform}@2@2.69.chromium1"
        external_dep: "infra/3pp/tools/automake/${platform}@2@1.15.chromium1"
    }
    verify {
        test: "verify.sh"
    }
}
