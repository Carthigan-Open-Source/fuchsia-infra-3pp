create {
  platform_re: "(linux|mac)-(amd64|arm64)"
  source {
    script { name: "fetch.py" }
  }

  package {
    version_file: ".versions/ruff.version"
  }
}

create {
  platform_re: "windows-amd64"
  source {
    script { name: "fetch.py" }
  }

  package {
    version_file: ".versions/ruff.version"
  }
}
