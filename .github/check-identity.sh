#!/usr/bin/env bash
set -euo pipefail
# Audit new history only. Never print mailbox values in public logs.
base=${BASE_SHA:-}
head=${HEAD_SHA:-HEAD}
if [[ -z $base || $base == 0000000000000000000000000000000000000000 ]]; then
  base=7b07ea797b74017cfd8dbf8d25ea055aebda8f75
fi
git log --format='%ae%n%ce' "$base..$head" |
  awk '!/^[^@[:space:]]+@users\.noreply\.github\.com$/ && $0!="noreply@github.com" {bad=1}
       END {if (bad) {print "Commit identity check failed. Use GitHub noreply addresses."; exit 1}}'
