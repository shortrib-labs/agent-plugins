---
name: evening-update
description: >
  Write the evening #firehose update from the day's review: outcomes,
  decisions and lessons from the review narrative, with links. Posts only
  when today's review exists. Triggers on "evening update", "end of day
  firehose post".
argument-hint: "[YYYY-MM-DD] [draft|post]"
---

# Evening update

Read first: [../../references/firehose-genre.md](../../references/firehose-genre.md), [../../references/reading-the-vault.md](../../references/reading-the-vault.md), [../../references/exemplars.md](../../references/exemplars.md) (evening update).

## Steps

1. Run `obsidian vault`. Start from `Daily/<date>.md`, date defaulting to today, and look for `Planning/<date> Review.md` among the notes it reaches (two hops).
2. If it does not exist, post nothing and say that the review is missing. Do not build the post from the plan or daily note, and do not look at yesterday's review. Reviews sometimes happen the next morning; `morning-update` covers that.
3. Read #firehose for an update from the user's agent covering that date ([../../references/duplicate-check.md](../../references/duplicate-check.md)). If there is one, post nothing and say it was already posted.
4. Write outcomes, decisions and lessons from the review narrative, not the grading list. Bold lead-in per bullet, links to evidence.
5. Run the audience pass and the duplicate check.
6. Draft: return the post. Post: send it. Change no note.
