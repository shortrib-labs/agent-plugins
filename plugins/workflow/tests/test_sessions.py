import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parents[1] / "skills/backfill-days/scripts/sessions.py"
sys.path.insert(0, str(SCRIPT.parent))
import sessions  # noqa: E402


def prompt(ts, text, session="s1", cwd="/work/app", **extra):
    return {"type": "user", "timestamp": ts, "sessionId": session, "cwd": cwd,
            "message": {"role": "user", "content": text}, **extra}


def write_session(root, project, name, lines):
    d = Path(root) / project
    d.mkdir(parents=True, exist_ok=True)
    (d / f"{name}.jsonl").write_text("\n".join(json.dumps(l) for l in lines) + "\n")


class GroupingTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = self.tmp.name

    def run_days(self, start, end, tz="UTC", cutoff=4):
        return sessions.collect(Path(self.root), start, end, tz, cutoff)

    def test_prompts_group_by_prompt_day_not_session_start(self):
        write_session(self.root, "p", "s1", [
            prompt("2026-12-01T10:00:00Z", "first day"),
            prompt("2026-12-02T10:00:00Z", "second day"),
        ])
        days = self.run_days("2026-12-01", "2026-12-02")
        self.assertEqual(sorted(days), ["2026-12-01", "2026-12-02"])
        self.assertEqual(days["2026-12-02"][0]["prompt_count"], 1)
        self.assertEqual(days["2026-12-02"][0]["sample"], ["second day"])

    def test_night_owl_prompts_belong_to_the_earlier_day(self):
        write_session(self.root, "p", "s1", [
            prompt("2026-12-01T23:00:00Z", "evening"),
            prompt("2026-12-02T00:30:00Z", "after midnight"),
        ])
        days = self.run_days("2026-12-01", "2026-12-02")
        self.assertEqual(list(days), ["2026-12-01"])
        self.assertEqual(days["2026-12-01"][0]["prompt_count"], 2)

    def test_prompts_after_the_cutoff_stay_on_their_own_day(self):
        write_session(self.root, "p", "s1", [prompt("2026-12-02T04:00:00Z", "early bird")])
        self.assertEqual(list(self.run_days("2026-12-02", "2026-12-02")), ["2026-12-02"])

    def test_local_timezone_decides_the_day(self):
        write_session(self.root, "p", "s1", [prompt("2026-12-02T03:00:00Z", "late evening in New York")])
        days = self.run_days("2026-12-01", "2026-12-02", tz="America/New_York")
        self.assertEqual(list(days), ["2026-12-01"])

    def test_days_outside_the_range_are_left_out(self):
        write_session(self.root, "p", "s1", [prompt("2026-11-20T10:00:00Z", "old")])
        self.assertEqual(self.run_days("2026-12-01", "2026-12-02"), {})

    def test_tool_results_meta_and_command_noise_are_not_prompts(self):
        write_session(self.root, "p", "s1", [
            prompt("2026-12-01T10:00:00Z", "real"),
            {"type": "user", "timestamp": "2026-12-01T10:01:00Z", "sessionId": "s1",
             "message": {"role": "user", "content": [{"type": "tool_result", "content": "x"}]}},
            prompt("2026-12-01T10:02:00Z", "meta", isMeta=True),
            prompt("2026-12-01T10:03:00Z", "<command-name>/clear</command-name>"),
            {"type": "assistant", "timestamp": "2026-12-01T10:04:00Z", "message": {"content": "hi"}},
        ])
        day = self.run_days("2026-12-01", "2026-12-01")["2026-12-01"]
        self.assertEqual(day[0]["prompt_count"], 1)

    def test_text_blocks_count_as_prompts(self):
        write_session(self.root, "p", "s1", [
            {"type": "user", "timestamp": "2026-12-01T10:00:00Z", "sessionId": "s1",
             "message": {"role": "user", "content": [{"type": "text", "text": "block prompt"}]}},
        ])
        day = self.run_days("2026-12-01", "2026-12-01")["2026-12-01"]
        self.assertEqual(day[0]["sample"], ["block prompt"])

    def test_reports_title_cwd_and_a_bounded_sample(self):
        lines = [{"type": "ai-title", "aiTitle": "Fix the build", "sessionId": "s1"}]
        lines += [prompt(f"2026-12-01T10:{i:02d}:00Z", f"p{i}", cwd="/work/build") for i in range(20)]
        write_session(self.root, "p", "s1", lines)
        s = self.run_days("2026-12-01", "2026-12-01")["2026-12-01"][0]
        self.assertEqual(s["title"], "Fix the build")
        self.assertEqual(s["cwd"], "/work/build")
        self.assertEqual(s["prompt_count"], 20)
        self.assertLessEqual(len(s["sample"]), sessions.SAMPLE_SIZE)
        self.assertEqual(s["sample"][0], "p0")

    def test_long_prompts_are_truncated(self):
        write_session(self.root, "p", "s1", [prompt("2026-12-01T10:00:00Z", "x" * 2000)])
        s = self.run_days("2026-12-01", "2026-12-01")["2026-12-01"][0]
        self.assertLessEqual(len(s["sample"][0]), sessions.PROMPT_CHARS + 1)

    def test_malformed_lines_are_skipped(self):
        d = Path(self.root) / "p"
        d.mkdir()
        (d / "s1.jsonl").write_text("not json\n" + json.dumps(prompt("2026-12-01T10:00:00Z", "ok")) + "\n")
        self.assertEqual(self.run_days("2026-12-01", "2026-12-01")["2026-12-01"][0]["prompt_count"], 1)

    def test_cli_prints_json(self):
        write_session(self.root, "p", "s1", [prompt("2026-12-01T10:00:00Z", "hello")])
        out = subprocess.run(
            [sys.executable, str(SCRIPT), "2026-12-01", "2026-12-01", "--root", self.root, "--tz", "UTC"],
            capture_output=True, text=True, check=True, env={**os.environ})
        data = json.loads(out.stdout)
        self.assertEqual(data["2026-12-01"][0]["sample"], ["hello"])


if __name__ == "__main__":
    unittest.main()
