---
name: plan-day
description: >
  Plan the workday in Obsidian: start from the last review, gather the calendar,
  Todoist and open meeting action items, ask what matters today, then write a
  plan note in Planning/. Use when the user wants to plan their day, start the
  morning, or asks "what's on for today". Triggers on "plan my day", "plan today",
  "morning plan", "plan-day".
argument-hint: "[YYYY-MM-DD]"
disable-model-invocation: true
allowed-tools: Bash(obsidian *), Bash(timeout *), Bash(icalpal *), Read, Glob, Grep
---

# Plan Day

Write `Planning/YYYY-MM-DD Plan.md` for the day, starting from the last review. The `review-day` skill writes the reviews this one reads, and each review ends with seeds for the next plan.

The optional argument is the date to plan, `YYYY-MM-DD`. Default: today.

## Prerequisites

1. Run `obsidian vault` and stop on failure, exactly as `inbox-process` does (see [../inbox-process/SKILL.md](../inbox-process/SKILL.md), Prerequisites).
2. Read [references/planning-notes.md](references/planning-notes.md) for where notes live, their frontmatter and the commands for writing them. Read [../inbox-process/references/obsidian-cli.md](../inbox-process/references/obsidian-cli.md) for the rest of the CLI and its caveats.

## Steps

1. **Check for an existing plan.** If `Planning/<date> Plan.md` exists, show it and ask before changing anything. Never overwrite it silently. Without an answer, leave it as it is.
2. **Find the last review.** Read the most recent `Planning/* Review.md` dated before the plan date. Pull out what carried over, what stalled and its seeds for tomorrow.
3. **Offer the missing review.** If there is no review for the last workday (Monday to Friday, skipping weekends), offer to write it first with `review-day`, giving the date. Some days the review comes that evening and some days the next morning, so assume neither. Ask, and do not write that review yourself.
4. **Gather today's context.** See [references/gathering-context.md](references/gathering-context.md): calendar through the `icalpal` skill, Todoist when its tools are available, and open action items from recent meeting notes.
5. **Link and flag meetings.** For each customer or prospect meeting, link the company's folder and flag the meetings that need prep. See [references/gathering-context.md](references/gathering-context.md).
6. **Ask what to accomplish.** Present what you found, including carried-over and seeded items, and ask what the user wants to accomplish today before writing anything.
7. **Write the plan.** Follow [references/planning-notes.md](references/planning-notes.md): create the note in `Planning/`, link the review it started from, and link the plan from the top of the daily note. If the daily note does not exist, do not create it; say so. Then read the plan and the daily note back with `obsidian read` to confirm the frontmatter and the link.

## Questions and unattended runs

A question is a message to the user, so put it in the reply. When the task asks for questions to be saved to a file, write each one there, as written to the user. A question the user has not answered is not an answer: do not guess and proceed on anything that would overwrite a note or write a review.
