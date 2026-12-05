#!/usr/bin/env bash
# Fetch every commit that a plugin's eval scenarios pin as a commit fixture, so
# `tessl eval run` can build the fixture archives from the local repository.
# Reads `$PLUGIN_DIR/evals/*/scenario.json`: each commit fixture in the
# `fixtures` map, and the legacy singular `fixture`, whose type defaults to
# commit. Each ref missing locally is fetched from origin at depth 1, which is
# enough for `git ls-tree` and `git archive`, and kept under
# refs/commit-fixtures/. Only a full commit SHA can be fetched this way; any
# other ref missing locally is reported as unfetched.
#
# When GITHUB_TOKEN is set, it authenticates these fetches only: it is passed
# to git through GIT_CONFIG_* environment variables of each fetch, so it is
# never written to git config or put on a command line.
#
# Prints a `::error::` line per ref it could not make available and writes
# those refs, one per line, to the file named by the second argument when one
# is given; exits 1 if there were any.

set -euo pipefail

if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
  echo "Usage: $0 <plugin-dir> [unfetched-refs-file]" >&2
  exit 2
fi

PLUGIN_DIR=$1
UNFETCHED_FILE=${2:-/dev/null}
: >"$UNFETCHED_FILE"

shopt -s nullglob
SCENARIOS=("$PLUGIN_DIR"/evals/*/scenario.json)
if [ "${#SCENARIOS[@]}" -eq 0 ]; then
  echo "No scenario.json under $PLUGIN_DIR/evals; nothing to fetch."
  exit 0
fi

REFS=$(jq -r '
  [(.fixtures // {} | .[]?), (.fixture // empty)]
  | .[]
  | select(type == "object" and (.type // "commit") == "commit" and (.ref | type) == "string")
  | .ref
' "${SCENARIOS[@]}" | sort -u)

if [ -z "$REFS" ]; then
  echo "No commit fixtures in $PLUGIN_DIR; nothing to fetch."
  exit 0
fi

has_commit() {
  git cat-file -e "$1^{commit}" 2>/dev/null
}

fetch() {
  local refspec="+$1:refs/commit-fixtures/$1"
  if [ -n "${GITHUB_TOKEN:-}" ]; then
    local auth
    auth=$(printf 'x-access-token:%s' "$GITHUB_TOKEN" | base64 -w0)
    GIT_CONFIG_COUNT=1 \
      GIT_CONFIG_KEY_0=http.https://github.com/.extraheader \
      GIT_CONFIG_VALUE_0="AUTHORIZATION: basic $auth" \
      git fetch --no-tags --no-write-fetch-head --depth=1 origin "$refspec"
  else
    git fetch --no-tags --no-write-fetch-head --depth=1 origin "$refspec"
  fi
}

FAILED=0
while IFS= read -r REF; do
  if has_commit "$REF"; then
    echo "Commit fixture ref $REF is already present."
    continue
  fi
  if ! [[ "$REF" =~ ^([0-9a-f]{40}|[0-9a-f]{64})$ ]]; then
    echo "::error::Commit fixture ref $REF is not in the checkout and is not a full commit SHA, so it cannot be fetched."
    echo "$REF" >>"$UNFETCHED_FILE"
    FAILED=1
    continue
  fi
  echo "Fetching commit fixture ref $REF"
  if fetch "$REF" && has_commit "$REF"; then
    continue
  fi
  echo "::error::Could not fetch commit fixture ref $REF from origin."
  echo "$REF" >>"$UNFETCHED_FILE"
  FAILED=1
done <<<"$REFS"

exit "$FAILED"

