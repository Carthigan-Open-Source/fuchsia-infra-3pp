create {
  platform_re: "(linux|mac)-(amd64|arm64)"
  source {
    git {
      repo: "https://fuchsia.googlesource.com/third_party/github.com/astral-sh/ruff"
    }
    patch_version: "1"
  }

  package {
    version_file: ".versions/ruff.version"
  }
}

create {
  platform_re: "windows-amd64"
  source {
    git {
      repo: "https://fuchsia.googlesource.com/third_party/github.com/astral-sh/ruff"
    }
    patch_version: "1"
  }

  package {
    version_file: ".versions/ruff.version"
  }
}
