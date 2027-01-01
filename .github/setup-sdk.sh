#!/usr/bin/env bash
# Used by the consumer action, CI and release builds. Read the pin as data.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
version=$(sed -nE 's/^ *toolchain: "([0-9]+\.[0-9]+\.[0-9]+)".*/\1/p' "$root/workspace.blood")
digest=$(tr -d '\r\n' < "$root/sdk.sha256")
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ && $digest =~ ^[a-f0-9]{64}$ ]]
[[ $(uname -sm) == 'Linux x86_64' ]]
dest=$(mktemp -d "$RUNNER_TEMP/blood.XXXXXXXX")
curl -fsSL --retry 3 "https://github.com/anomalyco/blood/releases/download/v$version/blood-$version-linux-x86_64.tar.gz" -o "$dest/sdk.tar.gz"
echo "$digest  $dest/sdk.tar.gz" | sha256sum --check - >&2
tar -xzf "$dest/sdk.tar.gz" -C "$dest"
printf '%s\n' "$dest"
