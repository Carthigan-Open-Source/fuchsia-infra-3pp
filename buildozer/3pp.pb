create {
  platform_re: "(linux|mac)-(amd64|arm64)|windows-amd64"
  source {
    script { name: "fetch.py" }
    unpack_archive: false
    cpe_base_address: "cpe:/a:google:buildozer"
    patch_version: "1"
  }

  build {}

  package {
    version_file: ".versions/buildozer.version"
  }

  verify {
    test: [ "verify.sh" ]
  }
}
