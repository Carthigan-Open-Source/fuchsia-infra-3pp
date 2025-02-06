create {
    platform_re: "TODO: b/394571429 - Re-enable"
    # platform_re: "linux-amd64|mac-(amd64|arm64)"
    source {
        script {
            name: "fetch.py"
        }
        patch_version: "1"
    }

    build {}

    verify {
        test: "verify.sh"
    }

    package {
        version_file: ".versions/black.version"
    }
}

upload {}
