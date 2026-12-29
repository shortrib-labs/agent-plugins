#!/usr/bin/env bash
# Runs from the clone root before every Tessl cloud run.
#
# Sets up commit signing from the factory environment's GIT_SIGNING_KEY
# secret, so factory runs can follow the rule that every commit is signed.
# The key can be an SSH private key or an armored PGP private key, given
# as-is, with literal \n escapes, with CRLF line endings, with its newlines
# flattened to spaces, or base64-encoded.
#
# GitHub marks a commit verified only when the committer's email belongs to
# the account that holds the key. Set GIT_SIGNING_NAME and GIT_SIGNING_EMAIL
# in the environment to commit as that account.
#
# The key is never printed.
set -eo pipefail

if [[ -z "${GIT_SIGNING_KEY:-}" ]]; then
  echo "GIT_SIGNING_KEY is not set; skipping commit signing setup"
  exit 0
fi

echo "Decoding GIT_SIGNING_KEY"
key="$GIT_SIGNING_KEY"
if [[ "$key" != *"-----BEGIN"* ]]; then
  key="$(printf '%s' "$key" | base64 -d 2>/dev/null || true)"
fi
key="${key//$'\r'/}"
if [[ "$key" != *$'\n'* ]]; then
  key="$(printf '%b' "$key")"
fi
# Secret stores often flatten newlines to spaces; rebuild the lines.
if [[ "$key" != *$'\n'* && "$key" =~ ^\ *(-----BEGIN\ [A-Z\ ]+-----)\ *(.*[^\ ])\ *(-----END\ [A-Z\ ]+-----)\ *$ ]]; then
  key="${BASH_REMATCH[1]}"$'\n'"${BASH_REMATCH[2]// /$'\n'}"$'\n'"${BASH_REMATCH[3]}"
fi
key_lines="$(printf '%s\n' "$key" | wc -l | tr -d ' ')"

case "$key" in
  *"-----BEGIN OPENSSH PRIVATE KEY-----"*)
    echo "Configuring SSH commit signing"
    install -d -m 700 "$HOME/.ssh"
    key_file="$HOME/.ssh/git_signing_key"
    (umask 077 && printf '%s\n' "$key" > "$key_file")
    if ! ssh-keygen -y -f "$key_file" > "$key_file.pub"; then
      echo "Could not load GIT_SIGNING_KEY ($key_lines lines after decoding)" >&2
      exit 1
    fi
    git config --global gpg.format ssh
    git config --global user.signingkey "$key_file"
    ;;
  *"-----BEGIN PGP PRIVATE KEY BLOCK-----"*)
    echo "Configuring PGP commit signing"
    # Take the fingerprint from the supplied key, not the keyring: a rerun
    # with a replacement key would otherwise keep signing with the old one.
    fingerprint="$(printf '%s\n' "$key" | gpg --batch --with-colons \
      --import-options show-only --import 2>/dev/null |
      awk -F: '$1 == "fpr" { print $10; exit }')"
    if [[ -z "$fingerprint" ]]; then
      echo "Could not load GIT_SIGNING_KEY ($key_lines lines after decoding)" >&2
      exit 1
    fi
    printf '%s\n' "$key" | gpg --batch --import 2>/dev/null
    git config --global gpg.format openpgp
    git config --global user.signingkey "$fingerprint"
    ;;
  *)
    echo "GIT_SIGNING_KEY is neither an OpenSSH nor a PGP private key ($key_lines lines after decoding)" >&2
    exit 1
    ;;
esac

git config --global commit.gpgsign true
git config --global tag.gpgsign true

if [[ -n "${GIT_SIGNING_NAME:-}" ]]; then
  echo "Setting committer name"
  git config --global user.name "$GIT_SIGNING_NAME"
fi
if [[ -n "${GIT_SIGNING_EMAIL:-}" ]]; then
  echo "Setting committer email"
  git config --global user.email "$GIT_SIGNING_EMAIL"
fi

echo "Checking that git can sign"
# Check in the clone the hook runs from: its own config can override the
# global settings above and a scratch repo would never see that.
if check_dir="$(git rev-parse --show-toplevel 2>/dev/null)"; then
  scratch=""
else
  scratch="$(mktemp -d)"
  check_dir="$scratch"
  git -C "$check_dir" init -q
fi
for setting in gpg.format user.signingkey; do
  global_value="$(git config --global --get "$setting" || true)"
  clone_value="$(git -C "$check_dir" config --get "$setting" || true)"
  if [[ "$clone_value" != "$global_value" ]]; then
    echo "The clone overrides $setting; commits would not use the configured key" >&2
    exit 1
  fi
done
if [[ "$(git -C "$check_dir" config --type=bool --get commit.gpgsign || true)" != "true" ]]; then
  echo "The clone sets commit.gpgsign to something other than true" >&2
  exit 1
fi
# commit-tree moves no branch; it ignores commit.gpgsign, hence -S.
empty_tree="$(git -C "$check_dir" mktree </dev/null)"
signed="$(git -C "$check_dir" -c user.name=check -c user.email=check@example.invalid \
  commit-tree -S -m "signing check" "$empty_tree")"
if ! git -C "$check_dir" cat-file commit "$signed" | grep -q '^gpgsig'; then
  echo "git produced an unsigned commit" >&2
  exit 1
fi
[[ -z "$scratch" ]] || rm -rf "$scratch"
echo "Commit signing is ready"
