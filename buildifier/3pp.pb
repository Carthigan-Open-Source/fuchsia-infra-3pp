create {
  platform_re: "linux-amd64|mac-(amd64|arm64)"
  source {
    script { name: "fetch.py" }
    unpack_archive: false
    cpe_base_address: "cpe:/a:google:buildifier"
    patch_version: "1"
  }

  build {}

  package {
    version_file: ".versions/buildifier.version"
  }

  verify {
    test: [ "verify.sh" ]
  }
}
