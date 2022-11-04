# This recipe generates a Java .jar file on a Linux host, which can run
# on any system.

create {
  platform_re: "linux-amd64"
  source {
    script { name: "fetch.py" }
    unpack_archive: true
    cpe_base_address: "cpe:/a:google:bazel_workspacelogparser"
    patch_version: "1"
  }

  build {
    no_toolchain: true
    tool: [ "bazel" ]
  }

  package {
    version_file: ".versions/bazel_workspacelogparser.version"
  }

  verify {
    test: [ "verify.sh" ]
  }
}

upload {
  universal: true
}
