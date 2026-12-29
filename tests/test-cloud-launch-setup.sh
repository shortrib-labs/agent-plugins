#!/usr/bin/env bash
# Tests .tessl/cloud-launch-setup.sh with throwaway keys. Every case gets its
# own HOME, GIT_CONFIG_GLOBAL and GNUPGHOME so nothing touches the real ones.
set -uo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
hook="$root/.tessl/cloud-launch-setup.sh"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

failures=0
pass() { echo "ok - $1"; }
fail() { echo "not ok - $1"; failures=$((failures + 1)); }

# new_env <name> sets up an isolated environment and a scratch clone.
new_env() {
  case_dir="$work/$1"
  mkdir -p "$case_dir/home" "$case_dir/gnupg" "$case_dir/clone"
  chmod 700 "$case_dir/gnupg"
  export HOME="$case_dir/home"
  export GIT_CONFIG_GLOBAL="$case_dir/gitconfig"
  export GNUPGHOME="$case_dir/gnupg"
  export GIT_CONFIG_NOSYSTEM=1
  : > "$GIT_CONFIG_GLOBAL"
  git -C "$case_dir/clone" init -q
}

# run_hook runs the hook from inside the scratch clone with the output hidden.
run_hook() {
  (cd "$case_dir/clone" && bash "$hook" > "$case_dir/out" 2>&1)
}

ssh_key() {
  ssh-keygen -q -t ed25519 -N '' -C test -f "$1"
}

# pgp_key <dir> <name> writes an armored secret key and its fingerprint.
pgp_key() {
  local home="$work/keygen-$2"
  mkdir -p "$home" && chmod 700 "$home"
  GNUPGHOME="$home" gpg --batch --quiet --passphrase '' \
    --quick-generate-key "$2 <$2@example.invalid>" ed25519 sign never 2>/dev/null
  GNUPGHOME="$home" gpg --batch --armor --export-secret-keys > "$1/$2.asc" 2>/dev/null
  GNUPGHOME="$home" gpg --batch --with-colons --list-secret-keys |
    awk -F: '$1 == "fpr" { print $10; exit }' > "$1/$2.fpr"
}

mkdir -p "$work/keys"
ssh_key "$work/keys/ssh"
pgp_key "$work/keys" one
pgp_key "$work/keys" two

# no key
new_env no-key
if (unset GIT_SIGNING_KEY; run_hook); then pass "no key skips with exit 0"; else fail "no key skips with exit 0"; fi

# SSH key with newlines flattened to spaces
new_env ssh
GIT_SIGNING_KEY="$(tr '\n' ' ' < "$work/keys/ssh")" run_hook
if [[ $? -eq 0 && "$(git config --global gpg.format)" == ssh ]]; then
  pass "flattened SSH key configures SSH signing"
else
  fail "flattened SSH key configures SSH signing"; cat "$case_dir/out"
fi

# malformed key
new_env malformed
if GIT_SIGNING_KEY="not a key" run_hook; then fail "malformed key fails"; else pass "malformed key fails"; fi

# rerun with a second PGP key
new_env rerun
GIT_SIGNING_KEY="$(cat "$work/keys/one.asc")" run_hook
GIT_SIGNING_KEY="$(cat "$work/keys/two.asc")" run_hook
if [[ $? -eq 0 && "$(git config --global user.signingkey)" == "$(cat "$work/keys/two.fpr")" ]]; then
  pass "rerun with a second PGP key signs with the second key"
else
  fail "rerun with a second PGP key signs with the second key"; cat "$case_dir/out"
fi

# clone that turns signing off
new_env gpgsign-off
git -C "$case_dir/clone" config commit.gpgsign false
if GIT_SIGNING_KEY="$(cat "$work/keys/one.asc")" run_hook; then
  fail "clone with commit.gpgsign=false fails"
else
  pass "clone with commit.gpgsign=false fails"
fi

# clone with its own signing key
new_env own-key
git -C "$case_dir/clone" config user.signingkey "$(cat "$work/keys/two.fpr")"
if GIT_SIGNING_KEY="$(cat "$work/keys/one.asc")" run_hook; then
  fail "clone with its own user.signingkey fails"
else
  pass "clone with its own user.signingkey fails"
fi

# a clean clone passes, so the failures above are not vacuous
new_env clean
if GIT_SIGNING_KEY="$(cat "$work/keys/one.asc")" run_hook; then
  pass "clean clone passes"
else
  fail "clean clone passes"; cat "$case_dir/out"
fi

exit $((failures > 0))
