# Gathering today's context

## Calendar

Use the `icalpal` skill in this plugin: `icalpal eventsToday -o json` for today. For another date, use `--from=<date> --days=1`. icalpal reads the macOS Calendar database and only runs on a Mac. If it fails, say so and plan without the calendar.

## Todoist

If the Todoist tools are available, fetch the tasks due on the plan date and the overdue ones. If they are not available, say so in the plan and continue. Do not stop and do not invent tasks.

## Open action items

Look at meeting notes (`type: meeting`) from the last 14 days, found with `obsidian search` and `obsidian read`. Collect:

- lines starting `TODO:`
- unchecked tasks, `- [ ]`
- phrases such as "follow up with"

Skip checked items. Name the meeting note each item came from.

## Customer and prospect meetings

A meeting is a customer or prospect meeting when it involves a company outside the user's own, by title or attendee domain. For each one, find the company's folder using the rules in [../../inbox-process/references/classification-rules.md](../../inbox-process/references/classification-rules.md): a folder of that name anywhere under `Projects/` or `Areas/`, at any depth, compared case-insensitively. Link the live folder in the plan.

A company with no folder is most likely a new prospect. Say so in the plan; do not create a folder.

Flag a meeting as needing prep when any of these hold:

- it is the first meeting with the company
- an open action item for that company is due or overdue
- the last meeting note for the company ended with a blocker or an open question
