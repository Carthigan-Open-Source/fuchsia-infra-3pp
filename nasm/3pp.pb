create {
    platform_re: "linux-amd64"
    source {
        url {
            download_url: "https://www.nasm.us/pub/nasm/releasebuilds/2.15.05/nasm-2.15.05.tar.gz"
            version: "2.15.05"
        }
        unpack_archive: true
        patch_version: "1"
    }
    build{}
}