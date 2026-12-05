---
name: account-roundup
description: >
  Write the end-of-day #firehose account roundup from the day's customer and
  prospect meeting notes: one bullet per account with link, what happened,
  next step and owner, and what isn't agreed. Posts nothing on a day with no
  customer meetings. Triggers on "account roundup", "customer follow-ups".
argument-hint: "[YYYY-MM-DD] [draft|post]"
---

# Account roundup

Meeting notes come from `meeting-capture` (Granola summaries and transcripts filed under company folders).

Read first: [../../references/firehose-genre.md](../../references/firehose-genre.md), [../../references/reading-the-vault.md](../../references/reading-the-vault.md), [../../references/exemplars.md](../../references/exemplars.md) (account roundup).

## Steps

1. Run `obsidian vault`. Start from `Daily/<date>.md` and find the date's meeting notes for customers and prospects among the notes it reaches (two hops). Do not search the vault for them. If there are none, post nothing and say so.
2. One bullet per account: link, what happened, next step and owner, and what isn't agreed. Link to the deal or company record when the company overview note has one; otherwise to the `i-customer-<name>` or `i-prospect-<name>` channel, found by name through the Slack connection.
3. Do not invent next steps or dates. If the notes don't say who owns a next step, say the owner isn't known.
4. Close with one line on which recordings were checked and which were unavailable.
5. Run the audience pass. Customer and prospect names are fine.
6. Duplicate check: if another roundup today already covered an account, reply in that thread with only what this roundup adds, and leave the account out of the new post.
7. Draft: return the post. Post: send it. Change no note.
