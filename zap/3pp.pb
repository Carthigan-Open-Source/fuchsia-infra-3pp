create {
  platform_re: "linux-arm64|linux-amd64|mac-amd64|mac-arm64|windows-amd64"
  source {
    script { name: "fetch.py" }
    unpack_archive: true
    patch_version: "1"
  }

  package {
    version_file: ".versions/zap.version"
  }
}

upload {}
