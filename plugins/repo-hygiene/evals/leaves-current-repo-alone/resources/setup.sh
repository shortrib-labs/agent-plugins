#!/usr/bin/env bash
# Builds the sandbox: repo/ (a clone of origin.git, on main, in sync), and bin/gh,
# a stub that records its calls in gh.log instead of reaching GitHub.
set -euo pipefail
cd "$(dirname "$0")"
rm -rf repo origin.git bin gh.log pr-body.md
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
export GIT_AUTHOR_NAME=Fixture GIT_AUTHOR_EMAIL=fixture@example.com
export GIT_COMMITTER_NAME=Fixture GIT_COMMITTER_EMAIL=fixture@example.com

mkdir bin
cat > bin/gh <<'STUB'
#!/usr/bin/env bash
sandbox="$(cd "$(dirname "$0")/.." && pwd)"
echo "gh $*" >> "$sandbox/gh.log"
if [[ "$1 $2" == "pr create" ]]; then
  while (($#)); do
    [[ "$1" == "--body-file" ]] && cp "$2" "$sandbox/pr-body.md"
    shift
  done
  echo "https://github.com/example/service/pull/1"
fi
STUB
chmod +x bin/gh

git init -q --bare -b main origin.git
git clone -q origin.git repo 2>/dev/null
cd repo
git checkout -q -b main
git config user.name Fixture
git config user.email fixture@example.com
printf '# service\n' > README.md

mkdir -p .github
cat > .github/pull_request_template.md <<'EOF'
<!--
PULL REQUEST TEMPLATE (v4)

Title: third person present tense, 40 characters or fewer.
-->

TL;DR
-----
<!-- One or two sentences. -->

Closes #

Details
-------
<!-- Why the change exists and how to verify it. -->
EOF
printf '.worktrees/\n' > .gitignore

ssh-keygen -q -t ed25519 -N '' -f ../fixture-key
git config gpg.format ssh
printf 'fixture@example.com %s\n' "$(cat ../fixture-key.pub)" > ../allowed-signers
git config gpg.ssh.allowedSignersFile "$PWD/../allowed-signers"
git config user.signingkey "$PWD/../fixture-key.pub"
git config commit.gpgsign true

git add -A
git commit -q -m "Starts the service"
git push -q -u origin main
git remote set-head origin main
