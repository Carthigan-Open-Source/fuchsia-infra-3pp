create {
    platform_re: "linux-(amd64|arm64)"

    source {
        url {
            download_url: "https://dl.google.com/android/repository/platform-tools-latest-linux.zip"
            version: "36.0.0"
            extension: ".zip"
        }
        unpack_archive: true
        patch_version: "2"
    }

    build{}

}

upload {
    pkg_prefix: "platform_tools"
}
