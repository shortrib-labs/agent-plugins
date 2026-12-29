# capture

Pull Granola summaries and transcripts for meeting notes. Default range: the last 7 days.

## Notes to capture

Find meeting notes (`type: meeting`) in the range whose `transcript:` is empty, anywhere in the vault, not only `Inbox/`. Use `event start` (or legacy `event_start`) for the date when present, and the note's `date` otherwise.

### Hand-written notes

A note with neither `event start` nor `event_start` is one the user wrote by hand. Match it to a Granola meeting on its date only on the evidence in [note-conventions.md](note-conventions.md#matching-a-note-without-event-start). A lone meeting on the date is a candidate, not a match.

- Exactly one meeting with evidence: set `event`, `event start`, `date` (per [note-conventions.md](note-conventions.md)), `attendees` and `company` from the calendar event with the same start instant (`icalpal`); with no calendar event, take them from Granola and say so in the report. Then capture it like any other note, and name the evidence in the report.
- No meeting with evidence, or more than one: put it on the Unmatched list with the reason. Never pick one, and write nothing for it.
- Never rename or move these notes: the name is the user's, and filing stays with `inbox-process` and `reconcile`. In the report, suggest the conventional name `reconcile` would give it.

## Match to Granola

1. `search_meetings` for the range, then `get_meetings` for the ids.
2. Match each note on `event start` (or `event_start`) first. Granola's `meeting_at` is UTC; compare instants, not wall-clock strings. Then use the title as a tie-breaker.
3. When several recordings share the instant, prefer the one the user captured (`captured_by_me`, or the owner is the user).
4. No match: list the note as "no Granola meeting" and move on.

## Write the notes

1. Summary note `Transcripts/<name> - Summary.md` from the meeting's AI summary, with frontmatter `type: summary`, `date` (the meeting note's) and `meeting: "[[<note name>]]"`.
2. Transcript: call `get_meeting_transcript` with offset 0 and keep following `next_offset` until it is empty, joining the pages in order into `Transcripts/<name> - Transcript.md`, with `type: transcript`, the same `date` and `meeting:`.
3. If the transcript is not accessible, for example because someone else captured the meeting, still write the summary, leave `transcript:` empty, and report why the transcript is missing.
4. On the meeting note, set `ai summary:`, `transcript:` (when written) and `granola:` (the Granola note URL). Use `obsidian property:set` only; never rewrite the note or touch its body.

## Meetings without a note

A Granola meeting has a note when a note in the range matched it, including a hand-written note matched above. It also has a note when an unmatched note without `event start` or `event_start` exists on the same date and could be its note. In that second case create nothing: list the meeting with the candidate notes so the user can decide.

For each remaining Granola meeting in the range, create one as `prepare` does, using the meeting's calendar time (which sets `event start` and `date`) and attendees (name it from the calendar event title when icalpal has the event, otherwise Granola's title), then capture it.

## Report

List per meeting: note, Granola match, the evidence for any match to a hand-written note, what was written, and anything missing.
