"""Tests for skills/repo-setup/scripts/check-repo.sh.

Run with: python3 -m unittest discover -s plugins/repo-hygiene/tests
"""

from __future__ import annotations

import os
import subprocess
import tempfile
import unittest
from pathlib import Path

SKILL = Path(__file__).resolve().parents[1] / "skills" / "repo-setup"
SCRIPT = SKILL / "scripts" / "check-repo.sh"
CANONICAL = (
    Path(__file__).resolve().parents[1]
    / "skills"
    / "writing-pull-requests"
    / "references"
    / "pull-request-template.md"
)

ENV = {
    **os.environ,
    "GIT_AUTHOR_NAME": "t",
    "GIT_AUTHOR_EMAIL": "t@example.com",
    "GIT_COMMITTER_NAME": "t",
    "GIT_COMMITTER_EMAIL": "t@example.com",
    # The developer's own signing config must not leak into the fixtures.
    "GIT_CONFIG_GLOBAL": os.devnull,
    "GIT_CONFIG_SYSTEM": os.devnull,
}


def git(cwd, *args):
    return subprocess.run(
        ["git", *args], cwd=cwd, env=ENV, check=True, capture_output=True, text=True
    ).stdout


class Fixture:
    """A working repo cloned from a bare origin, with one commit on main."""

    def __init__(self, test: unittest.TestCase):
        tmp = tempfile.TemporaryDirectory()
        test.addCleanup(tmp.cleanup)
        root = Path(tmp.name)
        self.origin = root / "origin.git"
        self.repo = root / "repo"
        git(root, "init", "-q", "--bare", "-b", "main", str(self.origin))
        git(root, "clone", "-q", str(self.origin), str(self.repo))
        git(self.repo, "checkout", "-q", "-b", "main")
        (self.repo / "README.md").write_text("hi\n")
        self.commit("README.md")
        git(self.repo, "push", "-q", "-u", "origin", "main")
        git(self.repo, "remote", "set-head", "origin", "main")

    def write(self, rel: str, text: str):
        path = self.repo / rel
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text)

    def commit(self, *paths: str):
        git(self.repo, "add", *paths)
        git(self.repo, "-c", "commit.gpgsign=false", "commit", "-q", "-m", "x")

    def check(self) -> dict[str, str]:
        out = subprocess.run(
            ["bash", str(SCRIPT)], cwd=self.repo, env=ENV, capture_output=True, text=True
        )
        result = {}
        for line in out.stdout.splitlines():
            key, _, value = line.partition("=")
            result[key] = value
        return result


class Preconditions(unittest.TestCase):
    def test_clean_default_branch_in_sync(self):
        r = Fixture(self).check()
        self.assertEqual(r["ready"], "yes")

    def test_dirty_tree_stops(self):
        f = Fixture(self)
        f.write("scratch.txt", "x")
        r = f.check()
        self.assertEqual(r["ready"], "no")
        self.assertIn("clean", r["blocker"])

    def test_other_branch_stops(self):
        f = Fixture(self)
        git(f.repo, "checkout", "-q", "-b", "chore/claude/something")
        r = f.check()
        self.assertEqual(r["ready"], "no")
        self.assertIn("default branch", r["blocker"])

    def test_behind_remote_stops(self):
        f = Fixture(self)
        f.write("a.txt", "a")
        f.commit("a.txt")
        git(f.repo, "push", "-q", "origin", "main")
        git(f.repo, "reset", "-q", "--hard", "HEAD~1")
        r = f.check()
        self.assertEqual(r["ready"], "no")
        self.assertIn("behind", r["blocker"])

    def test_ahead_of_remote_stops(self):
        f = Fixture(self)
        f.write("a.txt", "a")
        f.commit("a.txt")
        r = f.check()
        self.assertEqual(r["ready"], "no")
        self.assertIn("ahead", r["blocker"])

    def test_check_does_not_touch_the_repo(self):
        f = Fixture(self)
        before = git(f.repo, "for-each-ref") + git(f.repo, "status", "--porcelain")
        f.check()
        after = git(f.repo, "for-each-ref") + git(f.repo, "status", "--porcelain")
        self.assertEqual(before, after)


class Template(unittest.TestCase):
    def test_current_version_from_canonical(self):
        r = Fixture(self).check()
        self.assertEqual(r["template.current"], "v4")
        self.assertIn("(v4)", CANONICAL.read_text().splitlines()[1])

    def test_missing(self):
        r = Fixture(self).check()
        self.assertEqual(r["template.state"], "missing")
        self.assertEqual(r["template.path"], ".github/pull_request_template.md")

    def test_current(self):
        f = Fixture(self)
        f.write(".github/pull_request_template.md", CANONICAL.read_text())
        f.commit(".github/pull_request_template.md")
        r = f.check()
        self.assertEqual(r["template.state"], "current")

    def test_unversioned_header_is_older(self):
        f = Fixture(self)
        f.write(".github/pull_request_template.md", "<!--\nPULL REQUEST TEMPLATE\n\nold\n-->\n")
        f.commit(".github/pull_request_template.md")
        self.assertEqual(f.check()["template.state"], "older")

    def test_lower_versions_are_older(self):
        for header in ["PULL REQUEST TEMPLATE (v1)", "PULL REQUEST TEMPLATE (v3b)"]:
            with self.subTest(header=header):
                f = Fixture(self)
                f.write(".github/pull_request_template.md", f"<!--\n{header}\n-->\n")
                f.commit(".github/pull_request_template.md")
                self.assertEqual(f.check()["template.state"], "older")

    def test_no_header_is_unmarked(self):
        f = Fixture(self)
        f.write(".github/pull_request_template.md", "## Summary\n\n## Testing\n")
        f.commit(".github/pull_request_template.md")
        self.assertEqual(f.check()["template.state"], "unmarked")

    def test_newer_than_plugin_is_unmarked(self):
        f = Fixture(self)
        f.write(".github/pull_request_template.md", "<!--\nPULL REQUEST TEMPLATE (v9)\n-->\n")
        f.commit(".github/pull_request_template.md")
        self.assertEqual(f.check()["template.state"], "unmarked")

    def test_updates_the_template_where_it_lives(self):
        for rel in [
            ".github/PULL_REQUEST_TEMPLATE.md",
            "pull_request_template.md",
            "docs/pull_request_template.md",
        ]:
            with self.subTest(rel=rel):
                f = Fixture(self)
                f.write(rel, "<!--\nPULL REQUEST TEMPLATE\n-->\n")
                f.commit(rel)
                r = f.check()
                self.assertEqual(r["template.path"], rel)
                self.assertEqual(r["template.state"], "older")

    def test_first_location_in_search_order_wins(self):
        f = Fixture(self)
        f.write(".github/pull_request_template.md", "<!--\nPULL REQUEST TEMPLATE (v4)\n-->\n")
        f.write("docs/pull_request_template.md", "<!--\nPULL REQUEST TEMPLATE\n-->\n")
        f.commit(".github/pull_request_template.md", "docs/pull_request_template.md")
        r = f.check()
        self.assertEqual(r["template.path"], ".github/pull_request_template.md")
        self.assertEqual(r["template.others"], "docs/pull_request_template.md")

    def test_template_directory(self):
        f = Fixture(self)
        f.write(".github/PULL_REQUEST_TEMPLATE/bug.md", "## Bug\n")
        f.commit(".github/PULL_REQUEST_TEMPLATE/bug.md")
        r = f.check()
        self.assertEqual(r["template.path"], ".github/PULL_REQUEST_TEMPLATE/bug.md")
        self.assertEqual(r["template.state"], "unmarked")


class Worktrees(unittest.TestCase):
    def test_not_ignored(self):
        self.assertEqual(Fixture(self).check()["worktrees"], "not-ignored")

    def test_ignored(self):
        f = Fixture(self)
        f.write(".gitignore", ".worktrees/\n")
        f.commit(".gitignore")
        self.assertEqual(f.check()["worktrees"], "ignored")

    def test_ignored_without_trailing_slash(self):
        f = Fixture(self)
        f.write(".gitignore", ".worktrees\n")
        f.commit(".gitignore")
        self.assertEqual(f.check()["worktrees"], "ignored")


class Signing(unittest.TestCase):
    def test_off(self):
        f = Fixture(self)
        git(f.repo, "config", "commit.gpgsign", "false")
        r = f.check()
        self.assertEqual(r["signing.gpgsign"], "off")

    def test_missing_key(self):
        f = Fixture(self)
        git(f.repo, "config", "commit.gpgsign", "true")
        r = f.check()
        self.assertEqual(r["signing.gpgsign"], "on")
        self.assertEqual(r["signing.key"], "missing")

    def test_configured_and_config_untouched(self):
        f = Fixture(self)
        git(f.repo, "config", "commit.gpgsign", "true")
        git(f.repo, "config", "user.signingkey", "ABCD1234")
        before = (f.repo / ".git" / "config").read_text()
        r = f.check()
        self.assertEqual(r["signing.key"], "set")
        self.assertEqual((f.repo / ".git" / "config").read_text(), before)


if __name__ == "__main__":
    unittest.main()
