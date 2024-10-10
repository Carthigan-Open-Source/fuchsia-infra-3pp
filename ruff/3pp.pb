create {
  platform_re: "(linux|mac)-(amd64|arm64)"
  source {
    script { name: "fetch.py" }
    unpack_archive: true
    patch_version: "1"
  }

  package {
    version_file: ".versions/ruff.version"
  }
}

create {
  platform_re: "windows-amd64"
  source {
    script { name: "fetch.py" }
    unpack_archive: true
    patch_version: "1"
  }

  package {
    version_file: ".versions/ruff.version"
  }
}
