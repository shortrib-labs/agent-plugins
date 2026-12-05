# Reading the vault

Read the vault with the `obsidian` CLI, as the `shortrib-labs/workflow` skills do. Run `obsidian vault` first and stop if it fails; never fall back to reading or writing vault files directly.

- Plans: `Planning/YYYY-MM-DD Plan.md`, frontmatter `type: plan`, `date`.
- Reviews: `Planning/YYYY-MM-DD Review.md`, frontmatter `type: review`, `date`.
- Daily notes: `Daily/YYYY-MM-DD.md`, a bullet log with wiki-links.
- Meeting notes carry `type: meeting` and a `date`. Company names are wiki-links.

These are written by `plan-day` and `review-day` in `shortrib-labs/workflow`; its `references/planning-notes.md` has the full layout. Do not depend on it by path.

Turn wiki-links into plain names, or into Slack links when the Slack connection resolves the person or channel. Keep no mapping files.

## Scope: the daily note plus two hops

Every skill reads the vault from the relevant day's daily note (`Daily/YYYY-MM-DD.md`) and no further than two links out.

- Start from the day's daily note.
- Follow its links one hop, then follow the links in those notes one more hop. Stop there.
- This reaches daily → the day's plan → a project status note the plan links, and daily → an index note → a note captured that day and linked from the index. It does not reach a third hop.
- Do not search the rest of the vault. Do not run a vault-wide search for tags, dates or names, and do not open a note you did not reach by links. If something a skill needs is not reachable, say so and stop rather than hunting for it.
- Use `obsidian links path=<note>` to list a note's outgoing links, and `obsidian file path=<note>` for its `modified` date.

## Never edit the vault

The skills only read. They never edit, retag, rename or set properties on a vault note, so there is no `obsidian property:set` or `replace` in any skill. The caller tracks what it has drafted and posted; `tagged-highlights` returns each item with its source note and tagged line so the caller can recognize it. #firehose is the record of what was posted, and the skills read the channel when they need to know whether a day was already reported.
