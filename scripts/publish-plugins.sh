#!/usr/bin/env bash
# Publishes plugins at registry-latest plus a bump. The version in the manifest
# is a placeholder, so the computed version is written to the checkout only and
# never committed. See AGENTS.md, "Releases".
set -euo pipefail

plugin="${1:-}"
bump="${2:-patch}"
dry_run="${DRY_RUN:-false}"
push_tags="${PUSH_TAGS:-false}"
moderation_timeout="${MODERATION_TIMEOUT_SECONDS:-900}"

if [[ -z "$plugin" ]]; then
  echo "Usage: scripts/publish-plugins.sh <plugins/name|all> [patch|minor|major|none]" >&2
  exit 2
fi

case "$bump" in
  patch | minor | major | none) ;;
  *)
    echo "Unknown bump: $bump" >&2
    exit 2
    ;;
esac

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
level="$bump"
[[ "$level" == "none" ]] && level="-"

if [[ "$plugin" == "all" ]]; then
  mapfile -t plugins < <(find plugins -mindepth 2 -maxdepth 2 -path '*/.tessl-plugin' -prune -print | sed 's#/.tessl-plugin$##' | sort)
else
  plugins=("$plugin")
fi

# Waits for post-upload moderation. Registry versions are immutable, so a
# failure here cannot be retried at the same version and needs a person.
wait_for_moderation() {
  local name="$1" version="$2" deadline status
  deadline=$((SECONDS + moderation_timeout))
  while ((SECONDS < deadline)); do
    status="$(tessl plugin info "$name@$version" --json | jq -r '.version.moderationStatus // "pending"')"
    case "$status" in
      pass) return 0 ;;
      pending | processing | queued | running | null) sleep 15 ;;
      *)
        echo "::error::Moderation $status for $name@$version"
        return 1
        ;;
    esac
  done
  echo "::error::Moderation of $name@$version did not finish within ${moderation_timeout}s"
  return 1
}

failed=()

for path in "${plugins[@]}"; do
  manifest="$path/.tessl-plugin/plugin.json"
  if [[ ! -f "$manifest" ]]; then
    echo "Not a Tessl plugin: $path" >&2
    exit 1
  fi

  name="$(jq -r .name "$manifest")"
  manifest_version="$(jq -r .version "$manifest")"
  # A plugin that is not in the registry yet makes `info` fail, which is fine.
  registry_version="$(tessl plugin info "$name" --json 2>/dev/null | jq -r '.tile.latestVersion // empty' || true)"

  version="$(python3 "$script_dir/release_version.py" next "$manifest_version" "${registry_version:--}" "$level")"
  if [[ -z "$version" ]]; then
    echo "Nothing to publish for $name (registry ${registry_version:-none}, bump $bump)"
    continue
  fi
  echo "$name: registry ${registry_version:-none} -> $version"

  tmp="$(mktemp)"
  jq --arg v "$version" '.version = $v' "$manifest" >"$tmp"
  mv "$tmp" "$manifest"

  echo "::group::pre-publish validation $path"
  tessl plugin lint "$path"
  if [[ -d "$path/evals" ]] && find "$path/evals" -name task.md -print -quit | grep -q .; then
    tessl eval lint "$path"
  fi
  echo "::endgroup::"

  publish_args=(tessl plugin publish "$path")
  if [[ "$dry_run" == "true" ]]; then
    publish_args+=(--dry-run)
  fi

  echo "::group::${publish_args[*]}"
  if ! "${publish_args[@]}"; then
    echo "::endgroup::"
    echo "::error::Publishing $name@$version failed"
    failed+=("$name@$version")
    git checkout -- "$manifest"
    continue
  fi
  echo "::endgroup::"

  if [[ "$dry_run" != "true" ]]; then
    tag="$(basename "$path")-v$version"
    git tag "$tag"
    if [[ "$push_tags" == "true" ]]; then
      git push origin "refs/tags/$tag"
    fi
    wait_for_moderation "$name" "$version" || failed+=("$name@$version")
  fi

  git checkout -- "$manifest"
done

if [[ ${#failed[@]} -gt 0 ]]; then
  echo "::error::Failed: ${failed[*]}"
  exit 1
fi
