#!/usr/bin/env python3
"""Group Claude Code prompts by local day.

Usage: sessions.py START END [--root DIR] [--tz ZONE] [--cutoff HOUR]

Prints JSON: {"YYYY-MM-DD": [{session, title, cwd, prompt_count, first, last, sample}]}.
"""
import argparse
import json
import sys
from datetime import date, datetime, timedelta
from pathlib import Path
from zoneinfo import ZoneInfo

SAMPLE_SIZE = 8
PROMPT_CHARS = 300


def prompt_text(entry):
    """Return the user's typed text, or None for tool results, meta and command noise."""
    if entry.get("type") != "user" or entry.get("isMeta"):
        return None
    content = (entry.get("message") or {}).get("content")
    if isinstance(content, list):
        content = "\n".join(b.get("text", "") for b in content if b.get("type") == "text")
    if not isinstance(content, str):
        return None
    content = content.strip()
    # Slash-command and hook wrappers are harness text, not something the user wrote.
    if not content or content.startswith("<"):
        return None
    return content


def effective_day(stamp, tz, cutoff):
    local = datetime.fromisoformat(stamp.replace("Z", "+00:00")).astimezone(tz)
    # Work before the cutoff continues the evening before.
    return (local - timedelta(hours=cutoff)).date().isoformat(), local


def read_session(path, tz, cutoff):
    title, per_day = None, {}
    for raw in path.read_text(errors="replace").splitlines():
        try:
            entry = json.loads(raw)
        except json.JSONDecodeError:
            continue
        if entry.get("type") in ("ai-title", "summary"):
            title = entry.get("aiTitle") or entry.get("summary") or title
            continue
        text = prompt_text(entry)
        if text is None or not entry.get("timestamp"):
            continue
        day, local = effective_day(entry["timestamp"], tz, cutoff)
        bucket = per_day.setdefault(day, {"cwd": entry.get("cwd"), "times": [], "prompts": []})
        bucket["times"].append(local.isoformat(timespec="minutes"))
        bucket["prompts"].append(text if len(text) <= PROMPT_CHARS else text[:PROMPT_CHARS] + "…")
    return title, per_day


def collect(root, start, end, tz_name, cutoff):
    tz = ZoneInfo(tz_name) if tz_name else datetime.now().astimezone().tzinfo
    days = {}
    for path in sorted(Path(root).glob("*/*.jsonl")):
        title, per_day = read_session(path, tz, cutoff)
        for day, b in per_day.items():
            if not start <= day <= end:
                continue
            days.setdefault(day, []).append({
                "session": path.stem,
                "title": title,
                "cwd": b["cwd"],
                "prompt_count": len(b["prompts"]),
                "first": min(b["times"]),
                "last": max(b["times"]),
                "sample": b["prompts"][:SAMPLE_SIZE],
            })
    for sessions_ in days.values():
        sessions_.sort(key=lambda s: s["first"])
    return dict(sorted(days.items()))


def main():
    p = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    p.add_argument("start")
    p.add_argument("end")
    p.add_argument("--root", default=str(Path.home() / ".claude/projects"))
    p.add_argument("--tz", help="IANA zone; default is the machine's local zone")
    p.add_argument("--cutoff", type=int, default=4, help="hour at which a new day starts (default 4)")
    a = p.parse_args()
    for d in (a.start, a.end):
        date.fromisoformat(d)
    json.dump(collect(a.root, a.start, a.end, a.tz, a.cutoff), sys.stdout, indent=2, ensure_ascii=False)
    print()


if __name__ == "__main__":
    main()
