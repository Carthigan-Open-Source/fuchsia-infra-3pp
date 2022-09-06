create {
  platform_re: "linux-.*|mac-amd64|windows-amd64"
  source {
    script { name: "fetch.py" }
    unpack_archive: true
  }

  package {
    version_file: ".versions/arm-gcc-none-eabi.version"
  }
}

upload {}
