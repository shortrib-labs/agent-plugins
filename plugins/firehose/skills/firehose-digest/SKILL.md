---
name: firehose-digest
description: >
  Read #firehose since a start time and return what is worth the user's
  attention: nothing, one material update with its link, or a short read on
  what several posts add up to, plus threads where the user could add
  something. Never posts and never writes to the vault. Use for the hourly
  check of the channel. Triggers on "firehose digest", "what's new in
  firehose", "anything in firehose I should see".
argument-hint: "[start time, default: the last hour]"
---

# Firehose digest

Reads the channel and reports. The caller decides where the result goes (a DM, for example). Never post to the channel and never edit a note.

Read first: [../../references/reading-the-vault.md](../../references/reading-the-vault.md) (scope and no-writes rules), [references/relevance.md](references/relevance.md).

## Steps

1. Take the start time from the caller; default to one hour ago. Read #firehose through the Slack connection: new top-level posts and new thread replies since then.
2. Drop routine roundups and the Daily Ship Report, anything already reported (the caller's earlier digests, or a repeat of an earlier post), and posts by the user or the user's agent unless someone replied to them with something new.
3. Build the relevance list from the vault as [references/relevance.md](references/relevance.md) describes. Rank a post about a project, account or topic on the list, or one mentioning the user, above an equally busy post about something unrelated.
4. Return exactly one of:
   - Nothing, when the period was quiet or routine. Say "nothing worth your attention" and stop.
   - One material update, with its link.
   - A short read on what several posts add up to, with their links.
   Keep it short enough to read in a DM.
5. Add where the user could add something: a thread whose subject the user's notes suggest they can answer or have experience with. Give a one-line reason and the note it came from. Suggest only; never draft the reply. Leave this out when there is nothing to flag.
