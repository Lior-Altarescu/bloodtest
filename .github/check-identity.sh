#!/usr/bin/env bash
set -euo pipefail
# Check all reachable commits without exposing mailbox values in logs.
git log --format='%ae%n%ce' "${HEAD_SHA:-HEAD}" |
  awk '!/^[^@[:space:]]+@users\.noreply\.github\.com$/ && $0!="noreply@github.com" {bad=1}
       END {if (bad) {print "Commit identity check failed. Use GitHub noreply addresses."; exit 1}}'
