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
    version_file: ".versions/bazelisk-as-bazel.version"
  }
}

create {
  platform_re: "windows-amd64"
  source {
    script { name: "fetch.py" }
    unpack_archive: false
  }

  build {
    install: "install_win.sh"
  }

  package {
    version_file: ".versions/bazelisk-as-bazel.version"
  }
}

upload {}
