create {
    platform_re: "linux-(amd64|arm64)|mac-(amd64|arm64)"
    source {
        git {
            repo: "https://fuchsia.googlesource.com/third_party/github.com/madler/pigz"
            tag_pattern: "v%s"
        }
    }
}
create {
    platform_re: "linux-amd64|mac-(amd64|arm64)"
    build{
        external_dep: "infra/3pp/static_libs/zlib/${platform}@2@1.2.12.chromium.1"
    }
}
create {
    platform_re: "linux-arm64"
    build{
        external_dep: "infra/3pp/static_libs/zlib/linux-arm64@2@1.2.12.chromium.1"
    }
}
