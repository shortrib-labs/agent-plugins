# Sources

Gather each source separately, for the whole range, and keep what came from where. Each source returns factual per-day items. A source that found nothing for a day says so explicitly, so an empty day is a finding, not a gap.

## Claude Code sessions

Run the bundled script from this skill's directory:

`python3 scripts/sessions.py <start> <end>`

It reads `~/.claude/projects/*/*.jsonl` and prints JSON keyed by day. Each day lists its sessions with title, working directory, first and last prompt time, prompt count and a sample of prompts. Options: `--root` for another projects directory, `--tz` for an IANA zone (default: the machine's), `--cutoff` for the hour a day starts (default 4).

Prompts are grouped by their own timestamp, because long sessions span several days. Prompts before the cutoff land on the day before. The cutoff is a default: when a session clearly continues past 4am, or a new one clearly starts before it, follow session continuity instead.

Sessions say what was worked on, not what was achieved. Prefer a recap or experiment note the session wrote, found in the vault source below, over describing the session.

## Vault

List notes created or changed in the range with their birth and modification times, leaving out `Readwise/`. For example, `find "<vault path>" -name '*.md' -not -path '*/Readwise/*' -newermt <start> ! -newermt <day after end>` for modifications and `stat` for birth times. Get the vault path from `obsidian vault`, never hardcode it.

Sync can update modification times without a real edit. Read each note and check its content and its own date before counting it as work on that day.

## External sources

Dispatch one subagent per source, in parallel, for the whole range:

- Slack: messages the user posted, including those the user's bot posted on their behalf, with permalinks.
- Gmail, Google Calendar and Granola together: mail the user sent or acted on, meetings held, and meeting notes or transcripts.
- Linear: issues the user created, commented on or completed, and the result of work the Tessl factory agent did.

Tell each subagent to return per-day items with permalinks, to say when a day was empty, and to add nothing it cannot cite. If a connector is not available, skip it and report it in the proposal.
