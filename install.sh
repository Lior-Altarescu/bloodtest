#!/usr/bin/env bash
# Install an already built Linux binary from a trusted push, never a fork PR.
set -euo pipefail
[[ $(uname -sm) == 'Linux x86_64' ]] || { echo 'Requires Linux x86_64' >&2; exit 2; }
repo=Lior-Altarescu/bloodeval
run=$(gh run list --repo "$repo" --workflow check.yml --branch main --event push --status success --limit 1 --json databaseId --jq '.[0].databaseId // empty')
[[ $run =~ ^[0-9]+$ ]] || { echo 'No successful main build. Build from source instead.' >&2; exit 2; }
dir=$(mktemp -d)
trap 'rm -f "$dir/bloodeval-linux-x86_64.tar.gz" "$dir/SHA256SUMS" "$dir/bloodeval"; rmdir "$dir"' EXIT
gh run download "$run" --repo "$repo" --name bloodeval-linux-x86_64 --dir "$dir"
cd "$dir"
sha256sum --check SHA256SUMS
tar -xzf bloodeval-linux-x86_64.tar.gz bloodeval
./bloodeval --version
dest="${HOME}/.local/bin"
mkdir -p "$dest"
install -m 0755 bloodeval "$dest/bloodeval"
echo "Installed $dest/bloodeval from workflow run $run"
