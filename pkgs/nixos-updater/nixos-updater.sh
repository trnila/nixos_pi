#!/usr/bin/env bash
set -euox pipefail

SSH_KEY="$1"

if [ -z "$SSH_KEY" ]; then
  echo "Usage: $0 <ssh-key-path>"
  exit 1
fi

tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT
cd "$tmp_dir"

export GIT_SSH_COMMAND="ssh -i $SSH_KEY -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
git clone git@github.com:trnila/nixos_pi.git --depth 1 -b updater
cd nixos_pi
git config user.name 'trnila[bot]'
git config user.email '289797169+trnila[bot]@users.noreply.github.com'
nh os switch --update --commit-lock-file -L -R -j 1 ".#$HOSTNAME"
git push
