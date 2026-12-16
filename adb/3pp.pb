create {
    platform_re: "linux-(amd64|arm64)"

    source {
        url {
            download_url: "https://dl.google.com/android/repository/platform-tools-latest-linux.zip"
            version: "37.0.1"
            extension: ".zip"
        }
        unpack_archive: true
    }

    build{}

}

upload {
    pkg_prefix: "platform_tools"
}
