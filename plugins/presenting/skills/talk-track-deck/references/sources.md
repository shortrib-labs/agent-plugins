# Sources and queries that worked

## Granola

- `search_transcripts` with 4 to 6 keyword alternatives for the topic, no meeting filter, then `get_meeting_transcript` on chunk ids for the top hits. Customer calls where the user demos or explains are the richest; internal syncs give the planning rationale.
- The user's explanations show up in long turns. Skim for turns over a paragraph in the user's voice.
- Example, a deck on building a software factory: customer calls where the user demoed the idea, an internal sync on the planning rationale, and a session prep call. Searches on "factory", "loop", "skill", "eval" and "sandbox" found them.

## Obsidian vault

Get the vault path from `obsidian vault`, or use the working directory when it is the vault.

- `Inbox/` holds recent meeting notes and dictated thoughts. Notes titled "Thoughts on ..." are the user's own review voice.
- `Projects/`, `Ideas/` and `docs/` hold demo plans and approach notes.
- `Daily/` has day notes that sometimes carry the first sketch of a talk.
- Use `grep -ril` on the topic terms; skip `Archive/` and `Readwise/`.

## Session or event docs

Session descriptions, abstracts and agendas, read with whatever document connector is available. They set the title, format and timing; the deck's agenda and interactive slides come from them.
