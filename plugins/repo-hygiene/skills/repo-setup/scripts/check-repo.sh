#!/usr/bin/env bash
# Read-only checks for repo-setup. Prints key=value lines and changes nothing in
# the repository: no fetch, no config writes, no files.
set -uo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
canonical="$here/../../writing-pull-requests/references/pull-request-template.md"

# Header such as "PULL REQUEST TEMPLATE (v4)": prints the version ("v4"), or
# nothing when the header names none. Exit 1 when there is no header at all.
header_version() {
  local line
  line="$(head -n 5 "$1" | grep -m1 'PULL REQUEST TEMPLATE')" || return 1
  sed -n 's/.*PULL REQUEST TEMPLATE[[:space:]]*(\(v[0-9][0-9a-z]*\)).*/\1/p' <<<"$line"
}

# Splits "v3b" into the number and its suffix for comparison.
version_number() { sed 's/^v\([0-9]*\).*/\1/' <<<"$1"; }

template_state() {
  local version current
  current="$(header_version "$canonical")"
  if ! version="$(header_version "$1")"; then
    echo unmarked
  elif [[ -z "$version" ]]; then
    echo older
  elif [[ "$version" == "$current" ]]; then
    echo current
  elif (( $(version_number "$version") < $(version_number "$current") )); then
    echo older
  elif (( $(version_number "$version") == $(version_number "$current") )) && [[ "$version" < "$current" ]]; then
    echo older
  else
    # Newer than the plugin: never downgrade it automatically.
    echo unmarked
  fi
}

blocker=""
block() { [[ -n "$blocker" ]] || blocker="$1"; }

top="$(git rev-parse --show-toplevel 2>/dev/null)" || { echo "ready=no"; echo "blocker=not inside a git repository"; exit 0; }
cd "$top" || exit 1

default="$(git symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null | sed 's#^origin/##')"
if [[ -z "$default" ]]; then
  for candidate in main master; do
    git show-ref --verify --quiet "refs/remotes/origin/$candidate" && { default="$candidate"; break; }
  done
fi
branch="$(git symbolic-ref --quiet --short HEAD 2>/dev/null || echo "(detached)")"
echo "default_branch=${default:-unknown}"
echo "branch=$branch"

[[ -z "$(git status --porcelain)" ]] || block "working tree is not clean"
if [[ -z "$default" ]]; then
  block "cannot tell the default branch"
elif [[ "$branch" != "$default" ]]; then
  block "not on the default branch ($default)"
else
  remote="$(git ls-remote origin "refs/heads/$default" 2>/dev/null | cut -f1)"
  head="$(git rev-parse HEAD)"
  if [[ -z "$remote" ]]; then
    block "cannot reach origin/$default to confirm the branch is up to date"
  elif [[ "$remote" != "$head" ]]; then
    if git cat-file -e "$remote^{commit}" 2>/dev/null && git merge-base --is-ancestor "$remote" "$head"; then
      block "$default is ahead of origin/$default"
    else
      block "$default is behind origin/$default"
    fi
  fi
fi
if [[ -n "$blocker" ]]; then
  echo "ready=no"
  echo "blocker=$blocker"
else
  echo "ready=yes"
fi

echo "template.current=$(header_version "$canonical")"
found=()
for path in .github/pull_request_template.md .github/PULL_REQUEST_TEMPLATE.md pull_request_template.md docs/pull_request_template.md; do
  [[ -f "$path" ]] && found+=("$path")
done
if [[ -d .github/PULL_REQUEST_TEMPLATE ]]; then
  while IFS= read -r path; do found+=("$path"); done < <(find .github/PULL_REQUEST_TEMPLATE -type f | LC_ALL=C sort)
fi
if (( ${#found[@]} == 0 )); then
  echo "template.state=missing"
  echo "template.path=.github/pull_request_template.md"
else
  echo "template.state=$(template_state "${found[0]}")"
  echo "template.path=${found[0]}"
  others="$(IFS=,; echo "${found[*]:1}")"
  [[ -z "$others" ]] || echo "template.others=$others"
fi

if git check-ignore -q .worktrees/; then
  echo "worktrees=ignored"
else
  echo "worktrees=not-ignored"
fi

gpgsign="$(git config --type=bool --get commit.gpgsign 2>/dev/null || echo false)"
[[ "$gpgsign" == "true" ]] && echo "signing.gpgsign=on" || echo "signing.gpgsign=off"
[[ -n "$(git config --get user.signingkey 2>/dev/null)" ]] && echo "signing.key=set" || echo "signing.key=missing"
