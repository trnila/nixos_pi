#!/usr/bin/env bash
set -euo pipefail

tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT

cd "$tmp_dir"

git clone --depth 1 https://github.com/trnila/nixos_pi.git -b updater
cd nixos_pi
git config user.name 'trnila[bot]'
git config user.email '289797169+trnila[bot]@users.noreply.github.com'
nix flake update --commit-lock-file
if ! nix run nixpkgs#nh os switch -- -R .#pi; then
	curl -d 'nix failed' https://ntfy.sh/trnila_notif
fi
