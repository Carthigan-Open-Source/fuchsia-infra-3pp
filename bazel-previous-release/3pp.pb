# LINT.IfChange
# Packages the latest maintenance release from the previous major Bazel version
# (i.e., N-1 where N is the latest major Bazel release) into the same "bazel"
# CIPD package without updating the "latest" ref.
#
# For Linux and Mac the download is a self-contained executable, not
# packaged in a tarball or zipfile. For Windows the download is a
# zipfile containing a self-contained executable. This explains the
# different configs for the different platforms.

create {
  platform_re: "linux-(amd64|arm64)|mac-(amd64|arm64)"
  source {
    script { name: "fetch.py" }
    unpack_archive: false
    cpe_base_address: "cpe:/a:google:bazel"
    # Must match bazel/3pp.pb since both upload to the same "bazel" CIPD
    # package.
    patch_version: "10"
  }

  build {}

  package {
    version_file: ".versions/bazel.version"
    disable_latest_ref: true
  }

  verify {
    test: [ "verify.sh" ]
  }
}

create {
  platform_re: "windows-(amd64|arm64)"
  source {
    script { name: "fetch.py" }
    unpack_archive: true
    cpe_base_address: "cpe:/a:google:bazel"
    # Must match bazel/3pp.pb since both upload to the same "bazel" CIPD
    # package.
    patch_version: "10"
  }

  package {
    version_file: ".versions/bazel.version"
    disable_latest_ref: true
  }
}

upload {
  pkg_name_override: "bazel"
}
# LINT.ThenChange(/bazel/3pp.pb, /bazel-prerelease/3pp.pb)
