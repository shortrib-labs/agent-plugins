# Writing rules

## Additions only

Never rewrite or reorder what the user wrote. Insert new bullets in time order among the existing ones, using the times the sources give. Bullets with no time go after the existing ones. Every existing line must come through word for word.

`obsidian create ... overwrite` is the way to insert in the middle of a note. Use it only for a note the user approved bullets for, with the full text rebuilt from the note as it was read. After writing, read the note back and check that each original line is still there, unchanged and in its original order. If the note changed since you read it, stop and re-read.

A day with no note gets a new one with `date: YYYY-MM-DD` and `type: daily` frontmatter, as in the vault's daily note template. Never write a note for a day with no activity.

## Which day

Work after midnight that continues an evening session belongs to the day before. The cutoff is about 4am local time, or session continuity. A session from 11pm to 12:30am puts its after-midnight work on the earlier day.

## No empty days

Create nothing for a day with no activity in any source. Name those days in the proposal and again in the final report.

## Voice

First person, the way the user writes daily notes. Match the note's bullet marker, `*` or `-`, and nest related detail with tabs. Read the existing notes first; if the range has none, use the days just before it.

## Links

Link only to notes that exist, found with `obsidian search` or `obsidian files`. Check for name clashes before linking: `[[Talos]]` is a company account, not Talos Linux. When two notes could match, ask. Prefer a link to the recap or experiment note a session wrote over describing the session.

## No accidental tags

Write Slack channel names in backticks or inside link text. A bare `#channel` becomes an Obsidian tag, and a plugin copies it into the frontmatter.

## `#firehose`

Tag a bullet `#firehose` when it was posted to firehose, and add `firehose` to the note's `tags:` frontmatter if it is not already there. This is the only frontmatter change allowed. Use the `firehose` plugin's convention if it is installed.

## Attribution

Posts the user's Slack bot made on their behalf count as the user's. Work by the Tessl factory agent counts as agent work: report the result, not each state change.

## Noise and invention

Leave out automated alerts, newsletters, cold sales email and pure ticket churn. Add nothing that no source supports, and add no tasks or follow-ups.

## Metadata

Never put metadata in the note body: no source lists, timestamps or tool names. That is vault policy.
