#!/usr/bin/env bash
# Pin the published archive and its attested source. Never install PR builds.
set -euo pipefail
[[ $(uname -sm) == 'Linux x86_64' ]] || { echo 'Requires Linux x86_64' >&2; exit 2; }
repo=Lior-Altarescu/bloodtest
version=v0.6.0
commit=508908355026ea3fa10019c0fc059081afb7443e
sha=56b7665a1d28c2e857e08e961d6d97ec18580a2ff766c7164f0868304d831d2a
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
