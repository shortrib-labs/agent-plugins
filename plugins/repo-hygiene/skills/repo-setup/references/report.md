# Report

`scripts/check-repo.sh` prints `key=value` lines. Turn them into a report with one section per item.

## PR template

The current template is the file `writing-pull-requests` carries, `../writing-pull-requests/references/pull-request-template.md`. It is the only copy; never add a second one. The script reads its version from the header comment (`template.current`).

`template.state` says what to do:

- `current`: header names the current version. Nothing to do.
- `older`: header says `PULL REQUEST TEMPLATE` with no version or a lower one, so it is ours and stale. Will change: replace the file with the current template, in the place it already lives (`template.path`).
- `unmarked`: no header, or a version newer than the plugin carries. Needs a decision. Show `diff -u <template.path> <current template>` and ask whether to replace it, keep it, or stop. Some unmarked templates are deliberate; never overwrite one without an answer.
- `missing`: will change: install the current template at `.github/pull_request_template.md`.

When `template.others` lists more files, name them in the report as also present and untouched. Only the first one found, in the search order `writing-pull-requests` uses, is checked and updated.

## Ignored `.worktrees/`

`worktrees=ignored`: current. `worktrees=not-ignored`: will change by adding `.worktrees/` on its own line to `.gitignore` (create the file if missing, keep existing lines, end with a newline).

## Commit signing

Report only. `signing.gpgsign=off` means `commit.gpgsign` is not true here; fix with `git config commit.gpgsign true`. `signing.key=missing` means no `user.signingkey`; fix by setting it to the key id or, for SSH signing, `gpg.format ssh` plus the public key path. Say that git config is the user's machine and was left alone. Signing problems never block the other changes, but mention that the commit step needs signing to work.

## Layout

Start with a one-line verdict (everything current, or N items to change, M to decide). Then three short lists: Current, Will change, Needs your decision. For each decision, state the question and the options. End with what the skill is waiting on.
