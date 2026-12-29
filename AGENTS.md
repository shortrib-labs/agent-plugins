# Agent instructions

This repository manages a collection of Tessl agent plugins.

## Repository layout

- `plugins/<plugin-name>/` — one Tessl plugin per directory.
- `plugins/<plugin-name>/.tessl-plugin/plugin.json` — plugin manifest.
- `plugins/<plugin-name>/skills/<skill-name>/SKILL.md` — skill entrypoint.
- `plugins/<plugin-name>/skills/<skill-name>/references/` — supporting docs for complex skills.
- `plugins/<plugin-name>/evals/` — optional Tessl eval scenarios.
- `scripts/` — deterministic validation and release helpers.
- `.tessl/memory/` — private project memory for Tessl harness agents.

## Plugin conventions

- Use workspace prefix `shortrib-labs/` for plugin names.
- Keep plugin manifests `private: true` until publishing visibility is intentionally changed.
- Keep each `SKILL.md` short; move details to `references/`.
- Avoid markdown tables in skills and reference docs.
- For large prompts or generated context passed to Tessl CLI commands, write a file and reference the path. Do not use `$(cat file)` or `$(<file)` in CLI arguments.

## Validation

Run these before opening a PR:

```bash
scripts/validate-plugins.sh
```

For skill changes with Tessl credentials available:

```bash
scripts/review-changed-skills.sh origin/main
```

For release dry-runs:

```bash
DRY_RUN=true scripts/publish-plugins.sh plugins/<plugin-name> patch
```

## Skill evals

The `Skill eval` workflow runs `tessl eval run` on every PR that changes skills in a plugin with `evals/*/task.md` scenarios, and posts a `Skill eval report` comment with each variant's mean score, the lift over baseline, and the change since the previous push. The `skill-eval-gate` job in `plugin-validation.yml` fails when a changed plugin has no report; a low score never fails it.

- Do not run `tessl eval run` locally just to report scores. After pushing, wait for the `Skill eval report` comment and use it: report the scores and lift in the PR, and use "change since previous push" to judge whether a revision helped.
- If the eval job fails before producing a report for a reason unrelated to the change (for example an upload failure), re-run the failed job once, and say so on the PR.
- Making `skill-eval-gate` a required check is a repository ruleset setting, not a file in this repo.

## Creating a plugin

Prefer Tessl scaffolding:

```bash
tessl plugin new \
  --workspace shortrib-labs \
  --name shortrib-labs/<plugin-name> \
  --summary '<one-line summary>' \
  --path plugins/<plugin-name> \
  --skill-name <skill-name> \
  --skill-description '<when to use this skill>'
```

Then run validation. Don't add the plugin to `tessl.json`: that installs it into this repo, along with its MCP servers, for every agent session and factory run here. Only plugins that help work on the collection itself are installed, such as `repo-hygiene` and `plugin-collection-maintainer`.

## Releases

Plugins publish automatically when a PR merges to `main`. The `release:*` label on the PR decides the version bump for every plugin the PR changes.

- Do not edit `version` in `.tessl-plugin/plugin.json`. The publish workflow computes the version from the registry's latest plus the bump and sets it in its own checkout only. Manifests carry the placeholder `0.0.0`; it is never the real version.
- Labels: `release:major`, `release:minor`, `release:patch`, `release:none`. A PR that changes files under `plugins/<name>/` needs exactly one; the required `validate` check fails otherwise and re-runs when labels change.
- If the issue has a `release:*` label, apply the same label to the PR.
- If it has none, choose one, apply it to the PR, and post a PR comment with the reason, for example: "Calling this minor because it adds the `talk-track-deck` skill without changing existing behavior." `release:none` is for changes to plugin files that a user of the published plugin would not notice (manifest metadata, the version placeholder, evals only); merging publishes nothing, and the PR comment explains why like any other choice. Major is for breaking changes (removed or renamed skills or commands, changed behavior people rely on), minor for new skills or capabilities, patch for fixes and wording.
- If a human changed the label in review, leave it alone.
- Each publish pushes a `<plugin>-v<version>` tag, then waits for registry moderation and fails the run when it fails. Re-run a plugin by hand with the publish workflow's `workflow_dispatch`.

## Ticket-to-PR factory

GitHub Issues with the `tessl` label are delegated to Tessl for implementation.

- Action: `implement-ticket`
- Skill: `tessl/factory#implement-github-issue`
- Environment: `factory`
- Agent: `claude-code`
- Gate label: `tessl`

A delegated issue should include a clear goal, context, acceptance criteria, and validation commands. The factory opens one PR for the issue. Human comments, reviews, and check results wake `shepherd-pull-request` to keep the PR moving.

Remove the `tessl` label or close the issue to take work back from Tessl.

## Factory maintenance

The recurring maintenance loop is the Tessl schedule in `tessl.json`, not a GitHub Actions cron.

- Action: `plugin-collection-maintenance`
- Environment: `factory`
- Agent: `claude-code`
- Schedule: weekly on Monday morning America/New_York

The maintenance skill may open a focused PR, but it must not publish plugins. Publishing happens when a PR merges to `main` (see Releases) or by a person running the publish workflow.

# Agent Rules <!-- tessl-managed -->

@.tessl/RULES.md follow the [instructions](.tessl/RULES.md)
