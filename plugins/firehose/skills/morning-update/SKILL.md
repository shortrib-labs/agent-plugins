---
name: morning-update
description: >
  Write the morning #firehose update from the day's plan and the latest
  review: goal for the day, yesterday's result with numbers, any change of
  direction, and today's work. Covers yesterday too when its review was never
  posted. Use after the day's plan exists. Triggers on "morning update",
  "post my plan to firehose".
argument-hint: "[YYYY-MM-DD] [draft|post]"
---

# Morning update

Read first: [../../references/firehose-genre.md](../../references/firehose-genre.md), [../../references/reading-the-vault.md](../../references/reading-the-vault.md), [../../references/exemplars.md](../../references/exemplars.md) (morning update).

## Steps

1. Run `obsidian vault`. Read `Planning/<date> Plan.md`, the latest `Planning/* Review.md` before it, and the date's own note state. If there is no plan, say so and stop.
2. Check yesterday's review (the latest review before the date). If it exists and has no `firehose_posted` frontmatter, the post also covers yesterday: fold its outcomes into "yesterday". If it was posted, do not repeat it; mention only the result this morning's post builds on.
3. Write: the goal for the day, yesterday's result with numbers where they exist, any change of direction, today's work and why it matters. Link evidence.
4. Run the audience pass and the duplicate check.
5. Draft: return the post. Post: send it, then set `firehose_posted` on the plan note, and on yesterday's review when the post covered it.
