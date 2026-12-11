# Applying approved changes

Follow `rules/git-workflow.md`. Do only what the user approved.

1. Branch from the default branch: `chore/<user>/<purpose>`. The user is `claude` when an agent is working, otherwise the git user's handle. The purpose is a third-person verb phrase for the intent, for example `updates-pull-request-template` or `sets-up-repo-conventions`.
2. Make the approved edits.
   - Template: copy the current template over `template.path` (or to `.github/pull_request_template.md` when missing), making the parent directory if needed.
   - `.gitignore`: append `.worktrees/`.
3. Stage each changed file by name, then read `git diff --staged` before committing.
4. Commit with a signed commit. If signing fails, retry once, then stop and ask. Never use `--no-gpg-sign`.
5. Push the branch and open the PR with the `writing-pull-requests` skill. Use the repository's template if it now has one, which after this run is the current template. Say which items changed, and give the check the reviewer can run: `scripts/check-repo.sh` reports every item current once the PR merges.
6. If the user answered keep or stop on an unmarked template, leave the file alone and leave it out of the PR.
