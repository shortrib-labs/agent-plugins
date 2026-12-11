---
name: repo-setup
description: Use when asked to set up, bring up to date, or check a repository against the shared conventions, or when invoked as /repo-setup. Checks the PR template version, whether .worktrees/ is gitignored, and whether commit signing works, reports what is current and what would change, waits for approval, then opens a chore PR. Accepts --dry-run to write the report to a file and change nothing.
---

# Repo setup

Run from inside the repository to check. Nothing changes until the user approves the report.

1. Run `scripts/check-repo.sh` from the repository. It only reads. If it prints `ready=no`, tell the user the `blocker=` line and stop. Do not stash, switch branches, pull, or push to get past it.
2. Build the report from the script's output and the checks in [the report reference](references/report.md): the PR template (current, older, unmarked, or missing), whether `.worktrees/` is ignored, and commit signing. Sort each item into current, will change, or needs a decision.
3. Show the report.
   - `--dry-run`: write it to the file the user names, or `repo-setup-report.md` in the working directory if none, outside version control, then stop. Change nothing else.
   - Everything current: say so and stop. No branch, commit, or PR.
   - Otherwise ask for approval and wait. An unmarked template needs its own answer: replace, keep, or stop.
4. For approved changes only, follow [the apply reference](references/apply.md): a `chore/<user>/<purpose>` branch, files staged by name, a signed commit, and a PR written with the `writing-pull-requests` skill.

Never change git config. Signing problems are reported with the fix, and the user applies it. Running the skill again on a repository it already set up reports everything current and changes nothing.
