# prepare

Create a note for each of a day's meetings, before the meeting.

1. Read the day's events: `icalpal eventsToday -o json` for today, otherwise `icalpal events --from=<date> --to=<date> -o json`. Field names are in the icalpal skill's JSON reference. Keep only events starting on that date.
2. Skip events the user declined, all-day events, and events with no attendees besides the user. Say how many you skipped and why.
3. For each remaining event, build the name, `event start` and company as in [note-conventions.md](note-conventions.md), and compute the destination folder.
4. Look for an existing note that carries the event: search `event start` (or legacy `event_start`) values and `event:` titles in the destination folder, `Inbox/` and the company folder. The note's filename may differ from the convention; frontmatter decides. If one exists, leave it alone and report "already exists: <path>".
5. Otherwise create the note from the template at its destination (`obsidian create path="<folder>/<name>.md" template="Meeting Notes"`), creating the folder first only if it is the company's existing live folder that is somehow missing. Then set `event`, `event start`, `date` (see [note-conventions.md](note-conventions.md)), `attendees` and `company`.
6. Report each note created, skipped, or already present.
