# Note conventions

## Meeting note names

`YYYY-MM-DD <event title>`, from the calendar event's local start date and its title, cleaned as follows, in order:

1. Replace `/ \ : | < >` with `-`.
2. Remove `? * " # ^ [ ]` and emoji.
3. Collapse repeated spaces and repeated dashes, and trim the ends.

Examples:
- `Cisco/Tessl Weekly Sync` becomes `Cisco-Tessl Weekly Sync`.
- `R&D <> Sales Sync` becomes `R&D - Sales Sync`.
- `🍱 | Weekly Lunch & Learn` becomes `Weekly Lunch & Learn`.

Summaries and transcripts append ` - Summary` or ` - Transcript` to that name and live in `Transcripts/`, for example `Transcripts/2026-11-24 Cisco-Tessl Weekly Sync - Summary.md`. Create `Transcripts/` through `obsidian eval` when it is missing.

## Frontmatter

Meeting note, from `Templates/Meeting Notes.md`:
- `type: meeting`, `ai summary:` and `transcript:` come from the template.
- `event:` the original calendar title, unmodified.
- `event start:` the start time, ISO 8601 with offset (`2026-11-24T10:00:00-05:00`). A note carries an event when both `event` and `event start` match. Always write `event start`. Older notes may carry the legacy name `event_start`: read either, never write it, and do not rename it on notes you are not otherwise changing.
- `date:` the meeting's start time, not the template's creation day. Write `event start` converted to the vault's local time zone, without the offset, as `YYYY-MM-DDTHH:mm:ss` (`event start: 2026-11-24T10:00:00-05:00` gives `date: 2026-11-24T10:00:00`). Set it whenever a mode creates a note or gives one `event start`, with the other event fields. Do not rewrite `date` on notes that already carry an event.
- `attendees:` a list of email addresses.
- `company:` a wiki-link such as `"[[Cisco]]"`, only when the external attendees' email domains identify one.
- `granola:` the Granola note URL, added by capture.
- `ai summary:` and `transcript:` hold wiki-links such as `"[[2026-11-24 Cisco-Tessl Weekly Sync - Summary]]"`.

Summary and transcript notes: `type: summary` or `type: transcript`, the same `date` as their meeting note, and `meeting:` as a wiki-link to the meeting note.

Set properties with `obsidian property:set path=...`; lists take `type=list`. Merge into existing frontmatter and keep fields you do not recognize.

## Identifying the company

Match an external attendee's email domain (anything other than the user's own domain) to a company: `obsidian search query="<domain>"` finds the company's overview note, whose `domain:` property names it. When no domain identifies a company, leave `company:` out.

## Filing

Follow inbox-process's classification rules: a company with a live folder anywhere under `Projects/` or `Areas/` gets its notes there. Prospects are in `Projects/<Company>/`, customers in `Areas/Field Engineering/Accounts/<Company>/` and partners in `Areas/Tessl/Partners/<Company>/`. Find the live folder with `obsidian folders`; do not guess its category. A note with no known company goes to `Inbox/`. Create a missing folder only as inbox-process does, and never create one to file a note for an unknown company.
