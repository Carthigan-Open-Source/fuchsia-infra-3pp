create {
  platform_re: "linux-.*|mac-amd64|windows-amd64"
  source {
    script { name: "fetch.py" }
    unpack_archive: true
    patch_version: "1"
  }

  package {
    version_file: ".versions/gcc-arm-none-eabi.version"
  }
}

upload {}
