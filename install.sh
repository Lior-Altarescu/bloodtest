#!/usr/bin/env bash
# Pin the published archive and its attested source. Never install PR builds.
set -euo pipefail
[[ $(uname -sm) == 'Linux x86_64' ]] || { echo 'Requires Linux x86_64' >&2; exit 2; }
repo=Lior-Altarescu/bloodtest
version=v0.5.0
commit=e4b5685c8d5161b60ec26d4cb4ee3c91dd9e5dcc
sha=0d9190b29fdad03f7651d56f8ccab36ee5b62941e5b3bf45211698019464025e
archive=bloodtest-linux-x86_64.tar.gz
dir=$(mktemp -d)
trap 'rm -f "$dir/$archive" "$dir/bloodtest"; rmdir "$dir"' EXIT
curl --proto '=https' --proto-redir '=https' -fsSL --retry 3 "https://github.com/$repo/releases/download/$version/$archive" -o "$dir/$archive"
printf '%s  %s\n' "$sha" "$dir/$archive" | sha256sum --check -
gh attestation verify "$dir/$archive" --repo "$repo" \
  --signer-workflow "$repo/.github/workflows/check.yml" \
  --source-ref refs/heads/main --source-digest "$commit" --deny-self-hosted-runners
tar -xzf "$dir/$archive" -C "$dir" bloodtest
[[ $("$dir/bloodtest" --version) == "BloodTest ${version#v}" ]] || exit 1
dest="$HOME/.local/bin"
mkdir -p "$dest"
install -m 0755 "$dir/bloodtest" "$dest/bloodtest"
echo "Installed $dest/bloodtest $version"
echo "Try: $dest/bloodtest init returns-demo"
