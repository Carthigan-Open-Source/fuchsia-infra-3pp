create {
  platform_re: "linux-amd64"
  source {
    git {
      repo: "https://github.com/vim/vim"
      tag_pattern: "v%s"
    }
  }

  build {
  }

  package {
    version_file: ".versions/xxd.version"
  }
}

upload {}
