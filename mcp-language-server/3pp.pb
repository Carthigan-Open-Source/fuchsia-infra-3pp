create {
    platform_re: "linux-amd64"

    source {
        git {
            repo: "https://github.com/isaacphi/mcp-language-server.git"
            tag_pattern: "v%s"
        }
        patch_dir: "patches"
        patch_version: "cr0"
    }

    build {
        external_dep: "infra/3pp/tools/go/${platform}@2@1.21.1"
    }

    verify {
        test: "verify.sh"
    }
}

upload {}
