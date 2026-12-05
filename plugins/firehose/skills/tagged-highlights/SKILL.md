---
name: tagged-highlights
description: >
  Turn lines tagged #firehose in the Obsidian vault into short #firehose Slack
  posts, one per item. Reads the date's daily note plus two hops and never
  edits a note. Use for the hourly run, or when asked to post tagged
  highlights or firehose-tagged notes. Triggers on "tagged highlights", "post
  my #firehose items".
argument-hint: "[YYYY-MM-DD] [draft|post] [already-handled: note + line, ...]"
---

# Tagged highlights

One short post per line the user ended with `#firehose`. Default to a draft; post only when asked. Never edit a note.

Read first: [../../references/firehose-genre.md](../../references/firehose-genre.md), [../../references/reading-the-vault.md](../../references/reading-the-vault.md) (scope and no-writes rules), [../../references/exemplars.md](../../references/exemplars.md) (tagged highlight).

## Steps

1. Run `obsidian vault`. Take the date (default today) and the optional list of already-handled items, each a note plus the tagged line.
2. Collect the notes: `Daily/<date>.md`, the notes it links, and the notes those link. Stop at two hops. Do not search the vault for `#firehose`.
3. Keep only notes modified on the date (`obsidian file path=<note>`). An index note can link many older notes with old tags; adding a tag today modifies the note, so this keeps new tags and leaves the backlog alone.
4. In those notes take only lines ending in `#firehose`. The frontmatter `tags` also carry `firehose`; ignore that. Drop any item on the already-handled list, and any line tagged `#firehose/posted` from earlier use.
5. Read the whole note for context. Write one post per item, in the third person about the user, turning wiki-links into plain names or Slack links.
6. Run the audience pass ([../../references/audience-pass.md](../../references/audience-pass.md)) and the duplicate check ([../../references/duplicate-check.md](../../references/duplicate-check.md)).
7. Return each item with its source note and the tagged line, so the caller can record it as handled. Draft: return the posts. Post: send each one and include its permalink. Change no note either way.
