#!/usr/bin/env python3
# Copyright 2026 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.
"""3pp source fetcher for pure-Python protobuf wheels from chrome-python-ar."""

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
    "protobuf/"
)
_WHEEL_RE = re.compile(
    r"^protobuf-(?P<version>[0-9]+(?:\.[0-9]+)*)-py3-none-any\.whl$"
)


@dataclasses.dataclass(frozen=True)
class _Wheel:
    filename: str
    url: str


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


def _fetch_wheels() -> dict[str, _Wheel]:
    """Returns a mapping of version to wheel metadata."""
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
        if match:
            wheels[match.group("version")] = _Wheel(
                filename=filename, url=clean_url
            )
    return wheels


def do_latest() -> int:
    """Prints the latest stable protobuf wheel version in chrome-python-ar."""
    wheels = _fetch_wheels()
    if not wheels:
        print(f"No protobuf wheels found at {_INDEX_URL}", file=sys.stderr)
        return 1
    print(max(wheels, key=_version_key))
    return 0


def do_get_url(version: str) -> int:
    """Prints the 3pp download manifest JSON for the requested version."""
    wheels = _fetch_wheels()
    if version not in wheels:
        print(
            f"protobuf version {version} not found at {_INDEX_URL}",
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
    latest.set_defaults(func=lambda _opts: do_latest())

    get_url = sub.add_parser("get_url")
    get_url.set_defaults(
        func=lambda _opts: do_get_url(os.environ["_3PP_VERSION"])
    )

    opts = parser.parse_args()
    return opts.func(opts)


if __name__ == "__main__":
    sys.exit(main())
