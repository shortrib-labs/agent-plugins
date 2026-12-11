# repo-hygiene

Git, pull request, and working conventions shared by every Shortrib Labs and crdant repository, with a hook that enforces the git rules.

## Skills

- `writing-pull-requests`: finds and fills the repository's PR template, falling back to the canonical one.
- `repo-setup`: brings a repository up to the current conventions (PR template, ignored `.worktrees/`, working commit signing). Run it as `/repo-setup`, with `--dry-run` to only write the report.

## Changing the PR template

The canonical template is `skills/writing-pull-requests/references/pull-request-template.md`, and `repo-setup` reads that same file, so there is one copy. Its header comment names the version, `PULL REQUEST TEMPLATE (v4)`. `repo-setup` decides whether a repository's template is current by comparing that header.

When the template changes, bump the version in the header (`v4` to `v5`) in the same pull request. Without the bump, repositories on the old version look current and never get the update. Keep `.github/pull_request_template.md` in this repository in step with it.
