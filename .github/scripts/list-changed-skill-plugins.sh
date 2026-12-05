#!/usr/bin/env bash
# Print the plugin and tile directories whose skills changed between two
# commits and that carry eval scenarios at the head commit, as
# {"plugin_dir": [...]}. A changed skill is any path under a `skills/`
# directory, or a SKILL.md, whose nearest ancestor with a manifest
# (.tessl-plugin/plugin.json or tile.json) is the plugin. Fixtures, the
# archived harness tree, and installed copies under .tessl/ are not skills a
# pull request authors, so they are ignored. A directory named in
# skill-eval-skip-plugins.txt beside this script is left out too; the list is
# read from the script's own checkout, never from the commits it compares.

set -euo pipefail
export LC_ALL=C

if [ "$#" -ne 2 ]; then
  echo "Usage: $0 <base-commit> <head-commit>" >&2
  exit 2
fi

BASE_COMMIT=$1
HEAD_COMMIT=$2
SKIP_LIST="$(dirname "${BASH_SOURCE[0]}")/skill-eval-skip-plugins.txt"
CHANGED_PATHS=$(mktemp)
CANDIDATES=$(mktemp)
SORTED_CANDIDATES=$(mktemp)
trap 'rm -f "$CHANGED_PATHS" "$CANDIDATES" "$SORTED_CANDIDATES"' EXIT

# rev-parse resolves a path to its object id without reading the blob, so the
# listing also works in a blobless clone (the skill-eval-gate job in plugin-validation.yml).
has_manifest() {
  git rev-parse --verify --quiet "$HEAD_COMMIT:$1/.tessl-plugin/plugin.json" >/dev/null ||
    git rev-parse --verify --quiet "$HEAD_COMMIT:$1/tile.json" >/dev/null
}

# Exact line match after dropping comments and surrounding whitespace; a
# missing list skips nothing.
is_skip_listed() {
  [ -f "$SKIP_LIST" ] &&
    sed -e 's/#.*//' -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' "$SKIP_LIST" |
    grep -Fx -- "$1" >/dev/null
}

# grep reads the whole listing rather than stopping at the first match (-q):
# under pipefail, git killed by SIGPIPE would make a plugin look scenario-less.
has_scenarios() {
  git ls-tree -r --name-only "$HEAD_COMMIT" -- "$1/evals/" | grep '/task\.md$' >/dev/null
}

# Keep git diff outside a process substitution so a bad revision fails the
# script instead of looking like an empty diff.
git diff --name-only -z --no-renames --diff-filter=ACMRTD \
  "$BASE_COMMIT...$HEAD_COMMIT" >"$CHANGED_PATHS"

while IFS= read -r -d '' file; do
  case "$file" in
    .tessl/* | */.tessl/* | harness/archived/* | */fixtures/*) continue ;;
    skills/* | */skills/* | SKILL.md | */SKILL.md) ;;
    *) continue ;;
  esac
  dir=$(dirname "$file")
  while [ "$dir" != "." ]; do
    if has_manifest "$dir"; then
      printf '%s\0' "$dir" >>"$CANDIDATES"
      break
    fi
    dir=$(dirname "$dir")
  done
done <"$CHANGED_PATHS"

DIRS='[]'
if [ -s "$CANDIDATES" ]; then
  sort -zu "$CANDIDATES" >"$SORTED_CANDIDATES"
  while IFS= read -r -d '' dir; do
    if is_skip_listed "$dir"; then
      echo "Skipping $dir: listed in $SKIP_LIST, its evals are run by hand" >&2
    elif has_scenarios "$dir"; then
      DIRS=$(jq -cn --argjson dirs "$DIRS" --arg dir "$dir" '$dirs + [$dir]')
    else
      echo "Skipping $dir: no eval scenarios at HEAD" >&2
    fi
  done <"$SORTED_CANDIDATES"
fi

jq -cn --argjson dirs "$DIRS" '{plugin_dir: $dirs}'

