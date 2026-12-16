create {
    platform_re: "linux-(amd64|arm64)|mac-(amd64|arm64)"
    source {
        git {
            repo: "https://fuchsia.googlesource.com/third_party/github.com/psf/black"
            tag_pattern: "%s"
        }
        patch_version: "2"
    }

    build {
        external_tool: "infra/3pp/tools/cpython3/${platform}@3@3.14.8.chromium.1"
    }

    verify {
        test: "verify.sh"
    }

    package {
        version_file: ".versions/black.version"
    }
}

upload {}
