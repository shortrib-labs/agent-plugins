"""Tests for scripts/release_version.py.

Run with: python3 -m unittest discover -s tests
"""

from __future__ import annotations

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))

import release_version  # noqa: E402


class BumpTest(unittest.TestCase):
    def test_patch(self):
        self.assertEqual(release_version.bump("2.4.2", "patch"), "2.4.3")

    def test_minor_resets_patch(self):
        self.assertEqual(release_version.bump("2.4.2", "minor"), "2.5.0")

    def test_major_resets_minor_and_patch(self):
        self.assertEqual(release_version.bump("2.4.2", "major"), "3.0.0")

    def test_rejects_unknown_level(self):
        with self.assertRaises(ValueError):
            release_version.bump("1.0.0", "none")

    def test_rejects_non_semver(self):
        with self.assertRaises(ValueError):
            release_version.bump("latest", "patch")

    def test_drops_prerelease_suffix(self):
        self.assertEqual(release_version.bump("1.0.0-rc.1", "patch"), "1.0.1")


class NextVersionTest(unittest.TestCase):
    def test_bumps_registry_latest_not_manifest(self):
        # The manifest drifts when PRs merge out of order; the registry is truth.
        self.assertEqual(release_version.next_version("2.4.1", "2.4.2", "patch"), "2.4.3")

    def test_unpublished_plugin_publishes_manifest_as_is(self):
        self.assertEqual(release_version.next_version("1.0.0", None, "minor"), "1.0.0")

    def test_manifest_ahead_of_registry_publishes_as_is(self):
        self.assertEqual(release_version.next_version("1.1.0", "1.0.2", "patch"), "1.1.0")

    def test_manifest_equal_to_registry_bumps(self):
        self.assertEqual(release_version.next_version("1.1.0", "1.1.0", "patch"), "1.1.1")

    def test_placeholder_manifest_unpublished_bumps_from_zero(self):
        self.assertEqual(release_version.next_version("0.0.0", None, "minor"), "0.1.0")
        self.assertEqual(release_version.next_version("0.0.0", None, "major"), "1.0.0")

    def test_no_label_and_nothing_pending_returns_none(self):
        self.assertIsNone(release_version.next_version("0.0.0", "1.0.0", None))

    def test_none_label_publishes_nothing_for_placeholder_manifest(self):
        bump = release_version.release_bump(["release:none"])
        self.assertIsNone(release_version.next_version("0.0.0", "1.0.0", bump))

    def test_pending_catch_up_needs_no_label(self):
        self.assertEqual(release_version.next_version("1.1.0", "1.0.0", None), "1.1.0")


class ReleaseLabelTest(unittest.TestCase):
    def test_single_label(self):
        self.assertEqual(release_version.release_bump(["bug", "release:minor"]), "minor")

    def test_none_when_absent(self):
        self.assertIsNone(release_version.release_bump(["tessl"]))

    def test_none_label_means_no_bump(self):
        self.assertIsNone(release_version.release_bump(["release:none"]))

    def test_none_label_with_another_is_an_error(self):
        with self.assertRaises(ValueError):
            release_version.release_bump(["release:none", "release:patch"])

    def test_unknown_label_is_an_error(self):
        with self.assertRaises(ValueError):
            release_version.release_bump(["release:huge"])

    def test_multiple_labels_is_an_error(self):
        with self.assertRaises(ValueError):
            release_version.release_bump(["release:minor", "release:patch"])


if __name__ == "__main__":
    unittest.main()
