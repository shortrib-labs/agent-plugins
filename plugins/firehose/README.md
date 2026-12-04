# firehose

Skills for posting to the company's #firehose Slack channel from the Obsidian vault. Posts are written in the third person about the user, and the agent adds its own signature line.

Skills in this version:

- `tagged-highlights`: one short post per line tagged `#firehose`, run hourly.
- `morning-update`: the goal for the day, yesterday's result and today's work, from the plan and the latest review.
- `evening-update`: outcomes, decisions and lessons from the day's review.
- `account-roundup`: one bullet per customer or prospect from the day's meeting notes.

Every skill returns a draft by default and posts only when the caller says to. They share the references in `references/`: format guidance, exemplars, the audience pass and the duplicate check.

The plugin bundles no Slack MCP server. Use the Slack connection the agent already has, which resolves people and channels. Read the vault with the `obsidian` CLI. The `Planning/` notes come from `plan-day` and `review-day` in `shortrib-labs/workflow`; install it alongside this plugin.

Planned for later: `writeup` (spike or project report) and `event-recap` (conference highlights).
