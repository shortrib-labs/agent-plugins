#!/usr/bin/env bash
# Fails when a PR changes plugin files without exactly one release:* label.
# PR_LABELS holds the PR's label names, comma-separated.
set -euo pipefail

base_ref="${1:-}"
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

mapfile -t plugins < <("$script_dir/changed-plugins.sh" "$base_ref")
if [[ ${#plugins[@]} -eq 0 ]]; then
  echo "No plugin files changed; no release label needed."
  exit 0
fi

mapfile -t labels < <(tr "," "\n" <<<"${PR_LABELS:-}")
if ! bump="$(python3 "$script_dir/release_version.py" label "${labels[@]}")"; then
  echo "::error::Apply exactly one of release:major, release:minor, release:patch."
  exit 1
fi
if [[ -z "$bump" ]]; then
  echo "::error::This PR changes ${plugins[*]} and needs one of release:major, release:minor, release:patch."
  exit 1
fi
echo "Release bump: $bump for ${plugins[*]}"
