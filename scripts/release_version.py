#!/usr/bin/env python3
"""Computes the version a plugin publishes at.

The registry, not the manifest, is the source of truth for what was last
published, because PRs that merge out of order leave the manifest stale.

Usage:
  release_version.py label <label>...
  release_version.py next <manifest-version> <registry-latest|-> <bump|->
"""

from __future__ import annotations

import re
import sys

SEMVER = re.compile(r"^(\d+)\.(\d+)\.(\d+)(?:[-+].*)?$")
LEVELS = ("major", "minor", "patch")
LABEL_PREFIX = "release:"
# A release label that deliberately publishes nothing, for plugin changes
# users of the published plugin would not notice.
NO_RELEASE = "none"


def parse(version: str) -> tuple[int, int, int]:
    match = SEMVER.match(version)
    if not match:
        raise ValueError(f"not a semver version: {version!r}")
    return tuple(int(part) for part in match.groups())  # type: ignore[return-value]


def bump(version: str, level: str) -> str:
    if level not in LEVELS:
        raise ValueError(f"bump must be one of {', '.join(LEVELS)}, got {level!r}")
    major, minor, patch = parse(version)
    if level == "major":
        return f"{major + 1}.0.0"
    if level == "minor":
        return f"{major}.{minor + 1}.0"
    return f"{major}.{minor}.{patch + 1}"


def next_version(manifest: str, registry: str | None, level: str | None) -> str | None:
    """Returns the version to publish, or None when there is nothing to publish.

    A manifest ahead of the registry publishes as-is. That is the catch-up path
    for work merged before releases were label-driven; once manifests are the
    0.0.0 placeholder it never triggers.
    """
    if registry is None:
        if parse(manifest) > (0, 0, 0):
            return manifest
        return bump(manifest, level) if level else None
    if parse(manifest) > parse(registry):
        return manifest
    return bump(registry, level) if level else None


def release_bump(labels: list[str]) -> str | None:
    levels = [name[len(LABEL_PREFIX):] for name in labels if name.startswith(LABEL_PREFIX)]
    if len(levels) > 1:
        raise ValueError(f"expected at most one release label, found: {', '.join(levels)}")
    if levels and levels[0] not in (*LEVELS, NO_RELEASE):
        raise ValueError(f"unknown release label: {LABEL_PREFIX}{levels[0]}")
    if not levels or levels[0] == NO_RELEASE:
        return None
    return levels[0]


def main(argv: list[str]) -> int:
    try:
        if len(argv) >= 2 and argv[1] == "label":
            print(release_bump(argv[2:]) or "")
            return 0
        if len(argv) == 5 and argv[1] == "next":
            registry = None if argv[3] == "-" else argv[3]
            level = None if argv[4] == "-" else argv[4]
            print(next_version(argv[2], registry, level) or "")
            return 0
    except ValueError as error:
        print(error, file=sys.stderr)
        return 1
    print(__doc__, file=sys.stderr)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv))
