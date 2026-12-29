# reconcile

Bring meeting notes written before the convention into it. Default folder: `Inbox/`. `--dry-run` writes the proposal and changes nothing.

[capture](capture.md) now fills in the event fields for hand-written notes wherever they are filed, so reconcile is mainly for renaming and filing them.

## Propose

1. For each `type: meeting` note in the folder without `event start` or `event_start`, find the Granola meeting on the note's date. Match only on the evidence in [note-conventions.md](note-conventions.md#matching-a-note-without-event-start); a lone meeting on the date is a candidate, not a match.
2. A note with no meeting with evidence, or more than one, goes on an "Unmatched" list for the user. Never pick one.
3. For a match, find the calendar event with the same start instant (`icalpal`); its title gives the proposed name per [note-conventions.md](note-conventions.md). With no calendar event, use Granola's title and say so.
4. Show a table with columns: current name, proposed name, Granola match, evidence, destination folder. Follow it with the Unmatched list and reasons.
5. With `--dry-run`, save the table and the list to the file the task names (default `reconcile.md`) and stop. Run no commands that write.
6. Otherwise wait for the user's approval, which may cover a subset of rows. If the task already states which rows are approved, that is the approval.

## Apply approved rows

For each approved row, in order:
1. Rename through Obsidian: `timeout -k 5 60 obsidian eval code='await app.fileManager.renameFile(app.vault.getAbstractFileByPath("<from>"), "<to>"); return "renamed";'`. Never `mv`.
2. Set `event`, `event start`, `date` (per [note-conventions.md](note-conventions.md)), `attendees` and `company`.
3. File the note by the filing rules in note-conventions.md.
4. Run [capture](capture.md) on it.

Report rows applied, rows skipped, and the Unmatched list.
