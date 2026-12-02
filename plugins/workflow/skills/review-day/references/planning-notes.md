# Planning notes

Where plans and reviews live and how to write them. `plan-day` and `review-day` share these rules.

## Layout

- Daily notes: `Daily/YYYY-MM-DD.md`. The body is a bullet log of the day with wiki-links to meeting notes, companies and projects.
- Plans: `Planning/YYYY-MM-DD Plan.md`, frontmatter `type: plan` and `date: YYYY-MM-DD`.
- Reviews: `Planning/YYYY-MM-DD Review.md`, frontmatter `type: review` and `date: YYYY-MM-DD`.
- `Planning/` is a top-level folder outside PARA, like `Daily/`. Nothing else files into it. Never put plans or reviews under `Daily/`.
- Meeting notes carry `type: meeting` and a `date`. Company and project names are wiki-links.

## Creating Planning/

Never hardcode a vault path (use `obsidian vault`) and never use `mkdir` or `mv` inside the vault.

If `Planning/` is missing, create it through `obsidian eval` as described in [../../inbox-process/references/obsidian-cli.md](../../inbox-process/references/obsidian-cli.md) (Folders), with `timeout -k 5 60` and an `await` in the snippet.

## Writing a note

- Create: `obsidian create path="Planning/2026-12-02 Plan.md" content="<full note text>"`. Use `\n` for newlines in `content`. Without `overwrite`, the command fails when the note exists. Never pass `overwrite` unless the user approved replacing that exact note.
- Link from the daily note: `obsidian prepend path="Daily/2026-12-02.md" content="[[Planning/2026-12-02 Plan]]"`. Prepend places text after the frontmatter and before the existing body, so the link lands at the top of the note. When both a plan and a review exist, keep both links in the first lines, before any other content, and do not duplicate a link already there.
- If `Daily/<date>.md` does not exist, do not create it. Say that the daily note is missing and that the link was not added.
- Write nothing under `Daily/` except that link.

## Links between notes

- A plan links the review it started from, for example `Started from [[Planning/2026-12-01 Review]]`.
- A review links its plan, for example `Plan: [[Planning/2026-12-02 Plan]]`.

## Plan layout

Frontmatter, then the link to the review, then these sections:

- `Carried over`: items from the last review that carried over or stalled.
- `Seeds`: the seeds from the last review, as chosen by the user.
- `Today`: what the user said they want to accomplish, as a `- [ ]` list.
- `Meetings`: today's calendar, with company folder links and a prep flag on those that need it.
- `Tasks`: Todoist items due today or overdue, or a line saying the tools were not available.
- `Open action items`: from recent meeting notes, with the note each came from.
