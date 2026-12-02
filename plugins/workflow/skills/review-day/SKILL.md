---
name: review-day
description: >
  Review a workday in Obsidian: grade the plan item by item, write a narrative of
  outcomes and decisions, list daily-note items the narrative left out, surface
  action items and blockers from meeting notes, and end with seeds for tomorrow,
  saved as a note in Planning/. Use at the end of the day or the next morning.
  Triggers on "review my day", "end of day review", "daily review", "wrap up my day", "how did my day go", "review-day".
argument-hint: "[YYYY-MM-DD]"
disable-model-invocation: true
allowed-tools: Bash(obsidian *), Bash(timeout *), Read, Glob, Grep
---

# Review Day

Write `Planning/YYYY-MM-DD Review.md` for the day. The `plan-day` skill starts each morning from this review, so it ends with seeds for tomorrow.

The optional argument is the date to review, `YYYY-MM-DD`. Default: today. Reviewing yesterday the next morning is normal.

## Prerequisites

1. Run `obsidian vault` and stop on failure, exactly as `inbox-process` does (see [../inbox-process/SKILL.md](../inbox-process/SKILL.md), Prerequisites).
2. Read [references/planning-notes.md](references/planning-notes.md) for where notes live, their frontmatter and the commands for writing them. Read [../inbox-process/references/obsidian-cli.md](../inbox-process/references/obsidian-cli.md) for the rest of the CLI and its caveats.

## Steps

1. **Read the day.** Read `Planning/<date> Plan.md`, `Daily/<date>.md` and every meeting note the daily note links to. If there is no plan, say so and review the day without a progress section.
2. **Open with progress.** Grade each plan item as landed, shifted or stalled, using [references/grading.md](references/grading.md). Acknowledge carried-over items briefly.
3. **Write the narrative.** Outcomes, decisions and what the user learned, not a list of activities. Link companies, projects and topics with wiki-links. Keep background that belongs in the meeting notes out. If the `taste` skill is installed, apply it with its "Professional Narrative" adaptation.
4. **List the omissions.** List every daily-note item the narrative left out, and ask whether any belong. Do this without being asked.
5. **Surface action items and blockers.** Collect them from the day's meeting notes (`TODO:`, `- [ ]`, "follow up with", stated blockers), name the note each came from, and ask which matter.
6. **Seeds and write.** End with seeds for tomorrow. Write the review as described in [references/planning-notes.md](references/planning-notes.md), link it to the plan, and link it from the top of the daily note. If the daily note does not exist, do not create it; say so. Then read both notes back with `obsidian read` to confirm the frontmatter and the link.

## Questions and unattended runs

A question is a message to the user, so put it in the reply. When the task asks for questions to be saved to a file, write each one there, as written to the user. Write the review with the omissions and action items as proposals, marked as awaiting an answer, and fold in the user's answers when they are given.
