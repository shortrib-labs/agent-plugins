---
name: meeting-capture
description: >
  Name Obsidian meeting notes after their calendar events, pull each meeting's
  Granola summary and transcript into the vault, and reconcile older meeting
  notes with the calendar convention. Use when the user wants to prepare
  meeting notes, capture or sync meetings from Granola, save transcripts, or
  rename and reconcile old meeting notes. Triggers on "prepare meeting notes",
  "capture meetings", "pull Granola transcripts", "sync meetings",
  "reconcile meeting notes".
argument-hint: "prepare [date] | capture [from..to] | reconcile [folder] [--dry-run]"
allowed-tools: Bash(obsidian *), Bash(timeout *), Bash(icalpal *), Read, Glob, Grep
---

# Meeting Capture

Meeting notes are named after their calendar event and carry the event in their frontmatter, so a note matches its Granola meeting exactly: Granola's `meeting_at` is the calendar start time. Summaries and transcripts live in a top-level `Transcripts/` folder, outside PARA, and the meeting note links to them.

## Arguments

Parse `$ARGUMENTS` for a mode, then its options:
- `prepare [date]`: create notes for a day's events. Default: today.
- `capture [from..to]`: fetch summaries and transcripts. Default: the last 7 days.
- `reconcile [folder] [--dry-run]`: bring older notes into the convention. Default folder: `Inbox/`.

With no mode, ask which one. Read only the reference for the chosen mode, plus the shared ones it points to.

## Prerequisites

1. Run `obsidian vault`. If it fails or reports that the command line interface is not enabled, stop and say so; never fall back to `mv`, `mkdir` or direct file writes. Take the vault path from its output.
2. `capture` and `reconcile` need the Granola MCP tools (called as tools, not shell commands) `search_meetings`, `get_meetings` and `get_meeting_transcript`. If they are not available, say so and stop.
3. Read [references/note-conventions.md](references/note-conventions.md) for names, frontmatter and filing. Vault commands are in the workflow plugin's `skills/inbox-process/references/obsidian-cli.md`; read it (use `path=`, wrap `eval` in `timeout -k 5 60`, keep an `await` in any snippet that returns).

## Modes

- prepare: [references/prepare.md](references/prepare.md)
- capture: [references/capture.md](references/capture.md)
- reconcile: [references/reconcile.md](references/reconcile.md)

## Rules that hold in every mode

- Never overwrite a note, and never edit a meeting note's body: it is the user's own writing. Only frontmatter changes.
- Create, move and rename only through Obsidian. Rename with `app.fileManager.renameFile` so wiki-links update.
- Never guess a match. Anything ambiguous or unmatched goes on a list for the user: one line per note with its path and the reason, in the report file the task names, else shown in the reply.
- Save questions, tables and reports to files when the task names them, as well as showing them.
