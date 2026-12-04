---
name: tagged-highlights
description: >
  Turn lines tagged #firehose in the Obsidian vault into short #firehose Slack
  posts, one per item, and mark each line #firehose/posted afterwards. Use for
  the hourly run, or when asked to post tagged highlights or firehose-tagged
  notes. Triggers on "tagged highlights", "post my #firehose items".
argument-hint: "[draft|post]"
---

# Tagged highlights

One short post per line the user ended with `#firehose`, in a daily, meeting or inbox note. Default to a draft; post only when asked.

Read first: [../../references/firehose-genre.md](../../references/firehose-genre.md), [../../references/reading-the-vault.md](../../references/reading-the-vault.md), [../../references/exemplars.md](../../references/exemplars.md) (tagged highlight).

## Steps

1. Run `obsidian vault`, then search for notes containing `#firehose`. The note's frontmatter `tags` also carry `firehose`; leave that alone.
2. Take only lines ending in `#firehose`. Skip any line tagged `#firehose/posted`.
3. Read the whole note for context. Write one post per item, in the third person about the user, turning wiki-links into plain names or Slack links.
4. Run the audience pass ([../../references/audience-pass.md](../../references/audience-pass.md)) and the duplicate check ([../../references/duplicate-check.md](../../references/duplicate-check.md)).
5. Draft: return the posts and change nothing. Post: send each one, then change that line's tag to `#firehose/posted` so it is never picked up again.
