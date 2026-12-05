---
name: firehose-digest
description: >
  Read #firehose since a start time and return what is worth the user's
  attention: nothing, one material update with its link, or a short read on
  what several posts add up to. Judges from the channel alone, never reads
  the vault, never posts and never writes. Use for the hourly check of the
  channel. Triggers on "firehose digest", "what's new in firehose",
  "anything in firehose I should see".
argument-hint: "[start time, default: the last hour]"
---

# Firehose digest

Reads the channel and reports. The caller decides where the result goes (a DM, for example). Never post to the channel, never read the vault and never edit a note: everything needed to judge a post is in the channel.

Read first: [references/relevance.md](references/relevance.md).

## Steps

1. Take the start time from the caller; default to one hour ago. Read #firehose through the Slack connection: new top-level posts and new thread replies since then.
2. Drop anything already reported (the caller's earlier digests, or a repeat of an earlier post) and posts by the user or the user's agent unless someone replied to them with something new. Never drop a post for its format or because it recurs: roundups, customer follow-ups, the Daily Ship Report and other people's daily updates are judged item by item.
3. Judge what is left as [references/relevance.md](references/relevance.md) describes: the substance of each item, how people responded, whether it changes earlier posts, and whether it mentions or asks something of the user.
4. Return exactly one of:
   - Nothing, when no item is material. Say "nothing worth your attention" and stop.
   - One material update, with its link. When a regular post has one material item, report that item with a link to the post and leave the rest out.
   - A short read on what several posts add up to, with their links.
   Keep it short enough to read in a DM.
