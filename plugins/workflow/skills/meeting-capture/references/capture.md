# capture

Pull Granola summaries and transcripts for meeting notes. Default range: the last 7 days.

## Notes to capture

Find meeting notes (`type: meeting`) in the range whose `transcript:` is empty. Use `event_start` for the date. Notes without `event_start` belong to `reconcile`; list them and move on.

## Match to Granola

1. `search_meetings` for the range, then `get_meetings` for the ids.
2. Match each note on `event_start` first. Granola's `meeting_at` is UTC; compare instants, not wall-clock strings. Then use the title as a tie-breaker.
3. When several recordings share the instant, prefer the one the user captured (`captured_by_me`, or the owner is the user).
4. No match: list the note as "no Granola meeting" and move on.

## Write the notes

1. Summary note `Transcripts/<name> - Summary.md` from the meeting's AI summary, with frontmatter `type: summary`, `date` and `meeting: "[[<note name>]]"`.
2. Transcript: call `get_meeting_transcript` with offset 0 and keep following `next_offset` until it is empty, joining the pages in order into `Transcripts/<name> - Transcript.md`, with `type: transcript`, `date` and `meeting:`.
3. If the transcript is not accessible, for example because someone else captured the meeting, still write the summary, leave `transcript:` empty, and report why the transcript is missing.
4. On the meeting note, set `ai summary:`, `transcript:` (when written) and `granola:` (the Granola note URL). Use `obsidian property:set` only; never rewrite the note or touch its body.

## Meetings without a note

For each Granola meeting in the range that has no note, create one as `prepare` does, using the meeting's calendar time and attendees (name it from the calendar event title when icalpal has the event, otherwise Granola's title), then capture it.

## Report

List per meeting: note, Granola match, what was written, and anything missing.
