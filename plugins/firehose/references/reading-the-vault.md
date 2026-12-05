# Reading the vault

Read the vault with the `obsidian` CLI, as the `shortrib-labs/workflow` skills do. Run `obsidian vault` first and stop if it fails; never fall back to reading or writing vault files directly.

- Plans: `Planning/YYYY-MM-DD Plan.md`, frontmatter `type: plan`, `date`.
- Reviews: `Planning/YYYY-MM-DD Review.md`, frontmatter `type: review`, `date`.
- Daily notes: `Daily/YYYY-MM-DD.md`, a bullet log with wiki-links.
- Meeting notes carry `type: meeting` and a `date`. Company names are wiki-links.

These are written by `plan-day` and `review-day` in `shortrib-labs/workflow`; its `references/planning-notes.md` has the full layout. Do not depend on it by path.

Turn wiki-links into plain names, or into Slack links when the Slack connection resolves the person or channel. Keep no mapping files.

## Recording what was posted

Set `firehose_posted: <Slack permalink>` in the source note's frontmatter after posting, with `obsidian property:set name=firehose_posted value=<permalink> path=<note>`. A note with that field is already posted. Never post it again.
