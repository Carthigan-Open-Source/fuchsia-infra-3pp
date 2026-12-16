create {
    platform_re: "linux-amd64"
    source {
        url {
            download_url: "http://ftp.us.debian.org/debian/pool/main/a/acpica-unix/acpica-tools_20200925-1.2_amd64.deb"
            version: "2020.09.25"
            extension: ".deb"
        }
    }
    build {}
}
upload {}
