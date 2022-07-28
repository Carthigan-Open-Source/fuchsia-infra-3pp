create {
    platform_re: ".*-amd64"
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
