create {
    platform_re: "linux-amd64|mac-(amd64|arm64)"
    source {
        url {
            download_url: "http://www.dest-unreach.org/socat/download/socat-1.8.1.1.tar.gz"
            version: "1.8.1.1"
        }
        unpack_archive: true
    }
    build{}
}
