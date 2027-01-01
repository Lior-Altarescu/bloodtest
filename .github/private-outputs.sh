#!/usr/bin/env bash
# Synthetic data only. Do not send report contents or captured diagnostics to the job log.
set -euo pipefail
be=${1:?absolute CLI path}
d=$(mktemp -d)
cd "$d"
umask 022
"$be" init input >/dev/null
sed -i 's/Returns assistant/suite@example.invalid/;s/Revised/label@example.invalid/;s/window/case@example.invalid/;s/Can I return my shoes?/ask@example.invalid/;s/guaranteed/expected@example.invalid/' input/suite.yaml
sed -i 's/window/case@example.invalid/g;s/Can I return my shoes?/ask@example.invalid/g' input/answers/*.json
sed -i 's/within 30 days./within 30 days. answer@example.invalid/' input/answers/m2-c1.json
grep -q 'answer@example.invalid' input/answers/m2-c1.json
run() { "$be" "$@" >>console 2>&1; }
run ci input/suite.yaml --replay input/answers --out first
run ci input/suite.yaml --privacy strict --replay input/answers --out strict
run ci input/suite.yaml --privacy strict --replay input/answers --baseline strict/results.json --out next
run eval input/suite.yaml --replay input/answers --out history --include-text --html explicit.html
run history input/suite.yaml --offline --out history --html dashboard.html
grep -q 'Case history by variant' dashboard.html
code=0
run eval input/suite.yaml --replay input/answers --out history --include-text --privacy strict --html blocked.html || code=$?
test "$code" = 2 && test ! -e blocked.html || exit 1
status=0
grep -rFiq '@example.invalid' first strict next console explicit.html dashboard.html history || status=$?
test "$status" = 1
test -z "$(find first next strict history input explicit.html dashboard.html -perm /077 -print -quit)"
test "$(stat -c %a first/results.json)" = 600
test "$(stat -c %a first)" = 700
