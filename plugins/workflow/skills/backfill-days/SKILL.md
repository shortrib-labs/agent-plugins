---
name: backfill-days
description: >
  Rebuild Obsidian daily notes for a range of days from the record left elsewhere: Claude Code
  sessions, notes created or changed in the vault, Slack, email, the calendar, Granola and Linear.
  Proposes bullets per day first and writes only after approval, adding to existing notes without
  rewriting them. Use when daily notes have fallen behind. Triggers on "backfill my daily notes",
  "catch up my daily notes", "rebuild daily notes", "I fell behind on daily notes", "backfill-days".
argument-hint: "[YYYY-MM-DD] [YYYY-MM-DD]"
disable-model-invocation: true
allowed-tools: Bash(obsidian *), Bash(timeout *), Bash(python3 *), Bash(find *), Bash(stat *), Read, Glob, Grep, Agent
---

# Backfill Days

Rebuild `Daily/YYYY-MM-DD.md` for days the user fell behind on. `review-day` and `mirror` read these notes, so they are only as good as what this skill adds. `review-day` starts from a daily note; this skill builds the note.

Arguments are `[start] [end]` as `YYYY-MM-DD`. Default: the day after the last daily note with real content (more than frontmatter and a link line), through yesterday. Say which range you chose.

## Prerequisites

Run `obsidian vault` and stop on failure, exactly as `inbox-process` does (see [../inbox-process/SKILL.md](../inbox-process/SKILL.md), Prerequisites). Read [../inbox-process/references/obsidian-cli.md](../inbox-process/references/obsidian-cli.md) for the CLI and its caveats.

## Steps

1. **Gather each source on its own.** Follow [references/sources.md](references/sources.md): Claude Code sessions through the bundled script, the vault, and Slack, Gmail with Google Calendar and Granola, and Linear through parallel subagents. Skip connectors that are not available and say which.
2. **Read the existing daily notes** for the range and the few days before it. Match their voice, bullet marker and nesting, and note what they already say.
3. **Propose, and stop.** Your first reply is the proposal: the bullets for each day, in the user's voice, with the source behind each, then the days with no activity, the skipped connectors and any name clashes you need settled. Write nothing to the vault before the user approves.
4. **Apply** the approved bullets as additions only, then read each note back. See [references/writing-rules.md](references/writing-rules.md).

Read [references/writing-rules.md](references/writing-rules.md) before step 2. It holds the rules for night owl days, empty days, voice, links, tags and attribution.

## Questions and unattended runs

A question is a message to the user, so put it in the reply. When the task asks for questions or the proposal to be saved to a file, write it there, as written to the user, and make no vault change.
