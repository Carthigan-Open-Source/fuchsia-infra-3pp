#!/usr/bin/env python3
# Copyright 2026 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.
"""3pp source fetcher for Python 3.14 pydantic_core wheels."""

from __future__ import annotations

import argparse
import dataclasses
from html.parser import HTMLParser
import json
import os
import re
import sys
import urllib.parse
import urllib.request

_INDEX_URL = (
    "https://us-python.pkg.dev/chrome-python-ar/chrome-python-ar/simple/"
    "pydantic-core/"
)
_WHEEL_RE = re.compile(
    r"^pydantic_core-(?P<version>[0-9]+(?:\.[0-9]+)*)-cp314-cp314-"
    r"(?P<plat>[^/]+)\.whl$"
)
_PLATFORM_PATTERNS = {
    "linux-amd64": re.compile(
        r"(?:^|\.)(?:manylinux[^.]*_x86_64|linux_x86_64)(?:\.|$)"
    ),
    "linux-arm64": re.compile(
        r"(?:^|\.)(?:manylinux[^.]*_aarch64|linux_arm64|linux_aarch64)(?:\.|$)"
    ),
    "mac-amd64": re.compile(r"(?:^|\.)macosx_[0-9]+_[0-9]+_x86_64(?:\.|$)"),
    "mac-arm64": re.compile(r"(?:^|\.)macosx_[0-9]+_[0-9]+_arm64(?:\.|$)"),
}


@dataclasses.dataclass(frozen=True)
class _Wheel:
    filename: str
    url: str
    plat_tag: str


class _LinkParser(HTMLParser):
    """Collects href attributes from PEP 503 simple index anchor tags."""

    def __init__(self) -> None:
        super().__init__()
        self.links: list[str] = []

    def handle_starttag(
        self, tag: str, attrs: list[tuple[str, str | None]]
    ) -> None:
        if tag != "a":
            return
        for key, value in attrs:
            if key == "href" and value:
                self.links.append(value)


def _version_key(version: str) -> tuple[int, ...]:
    """Converts a dotted numeric version string into a comparable tuple."""
    return tuple(int(part) for part in version.split("."))


def _fetch_wheels_for_platform(platform: str) -> dict[str, _Wheel]:
    """Returns a mapping of version to wheel metadata for a 3pp platform."""
    if platform not in _PLATFORM_PATTERNS:
        raise ValueError(f"Unsupported 3pp platform: {platform}")
    plat_re = _PLATFORM_PATTERNS[platform]

    with urllib.request.urlopen(_INDEX_URL) as response:
        html = response.read().decode("utf-8")

    parser = _LinkParser()
    parser.feed(html)

    wheels: dict[str, _Wheel] = {}
    for href in parser.links:
        clean_url = urllib.parse.urldefrag(
            urllib.parse.urljoin(_INDEX_URL, href)
        ).url
        filename = os.path.basename(urllib.parse.urlparse(clean_url).path)
        match = _WHEEL_RE.match(filename)
        if not match:
            continue
        plat_tag = match.group("plat")
        if not plat_re.search(plat_tag):
            continue
        version = match.group("version")
        candidate = _Wheel(filename=filename, url=clean_url, plat_tag=plat_tag)
        existing = wheels.get(version)
        if existing is None or candidate.filename < existing.filename:
            wheels[version] = candidate
    return wheels


def do_latest(platform: str | None) -> int:
    """Prints the latest stable cp314 pydantic_core version."""
    if platform:
        versions = set(_fetch_wheels_for_platform(platform))
    else:
        version_sets = [
            set(_fetch_wheels_for_platform(p)) for p in _PLATFORM_PATTERNS
        ]
        versions = set.intersection(*version_sets) if version_sets else set()

    if not versions:
        print(
            f"No cp314 pydantic_core wheels found for {platform or 'all'} at "
            f"{_INDEX_URL}",
            file=sys.stderr,
        )
        return 1
    print(max(versions, key=_version_key))
    return 0


def do_get_url(version: str, platform: str) -> int:
    """Prints the 3pp download manifest JSON for version and platform."""
    wheels = _fetch_wheels_for_platform(platform)
    if version not in wheels:
        print(
            f"pydantic_core {version} for {platform} not found at {_INDEX_URL}",
            file=sys.stderr,
        )
        return 1
    wheel = wheels[version]
    print(
        json.dumps(
            {"url": [wheel.url], "ext": ".whl", "name": [wheel.filename]}
        )
    )
    return 0


def main() -> int:
    parser = argparse.ArgumentParser()
    sub = parser.add_subparsers(required=True)

    latest = sub.add_parser("latest")
    latest.set_defaults(
        func=lambda _opts: do_latest(os.environ.get("_3PP_PLATFORM"))
    )

    get_url = sub.add_parser("get_url")
    get_url.set_defaults(
        func=lambda _opts: do_get_url(
            os.environ["_3PP_VERSION"], os.environ["_3PP_PLATFORM"]
        )
    )

    opts = parser.parse_args()
    return opts.func(opts)


if __name__ == "__main__":
    sys.exit(main())
