#!/usr/bin/env bash
# Publishes what a merge to main released. Plugins changed since <before-sha>
# publish at the bump from the merged PR's release:* label; any plugin whose
# manifest is ahead of the registry publishes as-is (see release_version.py).
# RELEASE_LABELS holds the merged PR's label names, one per line.
set -euo pipefail

before="${1:-}"
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

changed=()
if [[ -n "$before" && ! "$before" =~ ^0+$ ]]; then
  mapfile -t changed < <("$script_dir/changed-plugins.sh" "$before")
fi

mapfile -t labels <<<"${RELEASE_LABELS:-}"
bump="$(python3 "$script_dir/release_version.py" label "${labels[@]}")"
if [[ ${#changed[@]} -gt 0 && -z "$bump" ]] && ! grep -qx "release:none" <<<"${RELEASE_LABELS:-}"; then
  echo "::warning::No release label found for ${changed[*]}; only catch-up publishes will run."
fi

status=0
while IFS= read -r path; do
  level=none
  for candidate in "${changed[@]}"; do
    [[ "$candidate" == "$path" ]] && level="${bump:-none}"
  done
  "$script_dir/publish-plugins.sh" "$path" "$level" || status=1
done < <(find plugins -mindepth 2 -maxdepth 2 -path '*/.tessl-plugin' -prune -print | sed 's#/.tessl-plugin$##' | sort)
exit $status
