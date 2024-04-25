create {
  platform_re: "(linux|mac)-(amd64|arm64)"
  source {
    script { name: "fetch.py" }
    unpack_archive: false
  }

  build {
    install: "install.sh"
  }

  package {
    version_file: ".versions/bazelisk.version"
  }
}

upload {}
