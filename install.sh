#!/usr/bin/env bash
# Install an already built Linux binary from a trusted push, never a fork PR.
set -euo pipefail
[[ $(uname -sm) == 'Linux x86_64' ]] || { echo 'Requires Linux x86_64' >&2; exit 2; }
repo=Lior-Altarescu/bloodtest
run=$(gh run list --repo "$repo" --workflow check.yml --branch main --event push --status success --limit 1 --json databaseId --jq '.[0].databaseId // empty')
[[ $run =~ ^[0-9]+$ ]] || { echo 'No successful main build. Build from source instead.' >&2; exit 2; }
commit=$(gh run view "$run" --repo "$repo" --json headSha --jq .headSha)
[[ $commit =~ ^[a-f0-9]{40}$ ]] || exit 2
dir=$(mktemp -d)
trap 'rm -f "$dir/bloodtest-linux-x86_64.tar.gz" "$dir/SHA256SUMS" "$dir/bloodtest"; rmdir "$dir"' EXIT
gh run download "$run" --repo "$repo" --name bloodtest-linux-x86_64 --dir "$dir"
cd "$dir"
archive=bloodtest-linux-x86_64.tar.gz
[[ $(sha256sum "$archive") == "$(cat SHA256SUMS)" ]] || exit 2
gh attestation verify "$archive" --repo "$repo" \
  --signer-workflow "$repo/.github/workflows/check.yml" \
  --source-ref refs/heads/main --source-digest "$commit" --deny-self-hosted-runners
tar -xzf bloodtest-linux-x86_64.tar.gz bloodtest
./bloodtest --version
dest="${HOME}/.local/bin"
mkdir -p "$dest"
install -m 0755 bloodtest "$dest/bloodtest"
echo "Installed $dest/bloodtest from workflow run $run"
